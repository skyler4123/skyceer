package main

import (
	"context"
	"encoding/json"
	"errors"
	"log"
	"net/http"
	"os"
	"os/signal"
	"strings"
	"sync"
	"syscall"
	"time"
)

type appConfig struct {
	port           string
	allowedOrigin  string
	tokenSecret    string
	internalSecret string
	railsURL       string
	maxBodyBytes   int64
	maxMessages    int
	maxChars       int
	streamTimeout  time.Duration
}

func envDefault(key, fallback string) string {
	if value := strings.TrimSpace(os.Getenv(key)); value != "" {
		return value
	}

	return fallback
}

func loadConfig() appConfig {
	return appConfig{
		port:           envDefault("PORT", "4100"),
		allowedOrigin:  envDefault("ALLOWED_ORIGIN", "http://localhost:3000"),
		tokenSecret:    envDefault("AI_STREAM_TOKEN_SECRET", "local_ai_stream_token_secret_2026"),
		internalSecret: envDefault("AI_INTERNAL_SECRET", "local_ai_internal_secret_2026"),
		railsURL:       envDefault("RAILS_INTERNAL_URL", "http://host.docker.internal:3000"),
		maxBodyBytes:   64 << 10,
		maxMessages:    40,
		maxChars:       20_000,
		streamTimeout:  5 * time.Minute,
	}
}

// streamGuard keeps at most one active stream per user on this instance. It is
// intentionally in-memory: production multi-instance coordination is a later
// work item (docs/AI_CHAT.md).
type streamGuard struct {
	mu     sync.Mutex
	active map[string]struct{}
}

func newStreamGuard() *streamGuard {
	return &streamGuard{active: make(map[string]struct{})}
}

func (g *streamGuard) acquire(userID string) bool {
	g.mu.Lock()
	defer g.mu.Unlock()

	if _, busy := g.active[userID]; busy {
		return false
	}

	g.active[userID] = struct{}{}
	return true
}

func (g *streamGuard) release(userID string) {
	g.mu.Lock()
	defer g.mu.Unlock()
	delete(g.active, userID)
}

type app struct {
	config       appConfig
	controlPlane *ControlPlane
	streams      *streamGuard
}

func newApp(config appConfig) *app {
	return &app{
		config:       config,
		controlPlane: NewControlPlane(config.railsURL, config.internalSecret, config.tokenSecret),
		streams:      newStreamGuard(),
	}
}

func (a *app) routes() http.Handler {
	mux := http.NewServeMux()
	mux.HandleFunc("/healthz", func(w http.ResponseWriter, _ *http.Request) {
		w.Header().Set("Content-Type", "application/json")
		_, _ = w.Write([]byte(`{"status":"ok"}`))
	})
	mux.Handle("/api/v1/chat/stream", a.cors(http.HandlerFunc(a.handleStream)))

	return mux
}

func (a *app) cors(next http.Handler) http.Handler {
	return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		origin := r.Header.Get("Origin")
		if origin != "" && origin != a.config.allowedOrigin {
			a.writeJSON(w, http.StatusForbidden, apiError{Errors: []string{"Origin not allowed."}})
			return
		}

		if origin != "" {
			w.Header().Set("Access-Control-Allow-Origin", origin)
			w.Header().Add("Vary", "Origin")
		}
		w.Header().Set("Access-Control-Allow-Methods", "POST, OPTIONS")
		w.Header().Set("Access-Control-Allow-Headers", "Authorization, Content-Type")
		w.Header().Set("Access-Control-Max-Age", "600")

		if r.Method == http.MethodOptions {
			w.WriteHeader(http.StatusNoContent)
			return
		}

		next.ServeHTTP(w, r)
	})
}

func (a *app) handleStream(w http.ResponseWriter, r *http.Request) {
	if r.Method != http.MethodPost {
		w.Header().Set("Allow", http.MethodPost)
		a.writeJSON(w, http.StatusMethodNotAllowed, apiError{Errors: []string{"Method not allowed."}})
		return
	}

	claims, err := verifyToken(bearerToken(r), a.config.tokenSecret, time.Now())
	if err != nil {
		a.writeJSON(w, http.StatusUnauthorized, apiError{Errors: []string{"Unauthorized."}})
		return
	}

	r.Body = http.MaxBytesReader(w, r.Body, a.config.maxBodyBytes)
	var payload struct {
		Messages []Message `json:"messages"`
	}

	if err := json.NewDecoder(r.Body).Decode(&payload); err != nil {
		var maxErr *http.MaxBytesError
		if errors.As(err, &maxErr) {
			a.writeJSON(w, http.StatusRequestEntityTooLarge, apiError{Errors: []string{"Request is too large."}})
			return
		}

		a.writeJSON(w, http.StatusUnprocessableEntity, apiError{Errors: []string{"Invalid request body."}})
		return
	}

	messages, err := a.validMessages(payload.Messages)
	if err != nil {
		a.writeJSON(w, http.StatusUnprocessableEntity, apiError{Errors: []string{err.Error()}})
		return
	}

	if !a.streams.acquire(claims.UserID) {
		a.writeJSON(w, http.StatusConflict, apiError{Errors: []string{"Another chat is already active. Wait for it to finish."}})
		return
	}
	defer a.streams.release(claims.UserID)

	ctx, cancel := context.WithTimeout(r.Context(), a.config.streamTimeout)
	defer cancel()

	setup, err := a.controlPlane.Fetch(ctx, bearerToken(r), messages)
	if err != nil {
		status, message := providerStatus(err)
		log.Printf("ai stream config failed user=%s company=%s status=%d", claims.UserID, claims.CompanyID, status)
		a.writeJSON(w, status, apiError{Errors: []string{message}})
		return
	}

	setSSEHeaders(w)
	controller := http.NewResponseController(w)
	emit := func(chunk Chunk) error {
		return writeSSE(w, controller, chunk)
	}

	log.Printf("ai stream start user=%s company=%s provider=%s messages=%d", claims.UserID, claims.CompanyID, setup.Provider, len(messages))

	if err := setup.streamGemini(ctx, messages, emit); err != nil {
		if errors.Is(err, context.Canceled) || errors.Is(err, context.DeadlineExceeded) || ctx.Err() != nil {
			log.Printf("ai stream aborted user=%s company=%s", claims.UserID, claims.CompanyID)
			return
		}

		log.Printf("ai stream failed user=%s company=%s: %v", claims.UserID, claims.CompanyID, err)
		_ = emit(Chunk{Error: err.Error()})
		return
	}

	_ = emit(Chunk{Done: true})
}

func (a *app) validMessages(input []Message) ([]Message, error) {
	if len(input) == 0 {
		return nil, errors.New("At least one message is required.")
	}

	if len(input) > a.config.maxMessages {
		return nil, errors.New("Too many messages in one request.")
	}

	messages := make([]Message, 0, len(input))
	totalChars := 0

	for _, message := range input {
		role := strings.TrimSpace(message.Role)
		content := strings.TrimSpace(message.Content)

		if role != "user" && role != "assistant" {
			return nil, errors.New("Each message needs a user or assistant role.")
		}

		if content == "" {
			return nil, errors.New("Each message needs text.")
		}

		totalChars += len(content)
		messages = append(messages, Message{Role: role, Content: content})
	}

	if totalChars > a.config.maxChars {
		return nil, errors.New("The conversation is too long. Start a new chat.")
	}

	return messages, nil
}

func (a *app) writeJSON(w http.ResponseWriter, status int, payload any) {
	w.Header().Set("Content-Type", "application/json")
	w.WriteHeader(status)
	_ = json.NewEncoder(w).Encode(payload)
}

func bearerToken(r *http.Request) string {
	header := r.Header.Get("Authorization")
	if !strings.HasPrefix(header, "Bearer ") {
		return ""
	}

	return strings.TrimSpace(strings.TrimPrefix(header, "Bearer "))
}

func main() {
	config := loadConfig()
	server := &http.Server{
		Addr:              ":" + config.port,
		Handler:           newApp(config).routes(),
		ReadHeaderTimeout: 10 * time.Second,
		IdleTimeout:       120 * time.Second,
	}

	go func() {
		log.Printf("ai streamer listening on :%s", config.port)
		if err := server.ListenAndServe(); err != nil && !errors.Is(err, http.ErrServerClosed) {
			log.Fatalf("ai streamer failed: %v", err)
		}
	}()

	stop := make(chan os.Signal, 1)
	signal.Notify(stop, syscall.SIGINT, syscall.SIGTERM)
	<-stop

	ctx, cancel := context.WithTimeout(context.Background(), 5*time.Second)
	defer cancel()
	_ = server.Shutdown(ctx)
}
