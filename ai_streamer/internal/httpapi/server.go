package httpapi

import (
	"context"
	"encoding/json"
	"errors"
	"net/http"
	"strings"
	"sync"
	"time"
	"unicode/utf8"

	"skyceer/ai_streamer/internal/config"
	"skyceer/ai_streamer/internal/providers"
	"skyceer/ai_streamer/internal/sse"
	"skyceer/ai_streamer/internal/token"
)

// SetupProvider is the Rails control-plane client used for one session.
type SetupProvider interface {
	Setup(ctx context.Context, sessionID string) (providers.SessionSetup, error)
}

// AdapterFactory resolves the provider named by the setup payload.
type AdapterFactory func(name string) (providers.Adapter, error)

// Server is the stateless HTTP/SSE data plane.
type Server struct {
	cfg      config.Config
	setup    SetupProvider
	adapters AdapterFactory

	mu      sync.Mutex
	streams map[string]*streamEntry
}

type streamEntry struct {
	cancel context.CancelFunc
}

// New builds a server. Setup/adapters may be nil for the health endpoint.
func New(cfg config.Config, setup SetupProvider, adapters AdapterFactory) *Server {
	return &Server{
		cfg: cfg, setup: setup, adapters: adapters,
		streams: make(map[string]*streamEntry),
	}
}

// Routes returns the streamer's HTTP handler.
func (s *Server) Routes() http.Handler {
	mux := http.NewServeMux()
	mux.HandleFunc("/healthz", s.handleHealth)
	mux.HandleFunc("/api/v1/chat/stream", s.handleStream)
	return mux
}

func (s *Server) handleHealth(w http.ResponseWriter, r *http.Request) {
	if r.Method != http.MethodGet {
		http.Error(w, "method not allowed", http.StatusMethodNotAllowed)
		return
	}
	w.Header().Set("Content-Type", "application/json")
	_, _ = w.Write([]byte(`{"status":"ok"}`))
}

func (s *Server) handleStream(w http.ResponseWriter, r *http.Request) {
	if !s.applyCORS(w, r) {
		return
	}
	if r.Method == http.MethodOptions {
		w.WriteHeader(http.StatusNoContent)
		return
	}
	if r.Method != http.MethodPost {
		writeErrors(w, http.StatusMethodNotAllowed, "Method not allowed.")
		return
	}
	if s.setup == nil || s.adapters == nil {
		writeErrors(w, http.StatusServiceUnavailable, "The assistant is unavailable right now.")
		return
	}

	claims, err := s.verifyBearer(r)
	if err != nil {
		writeErrors(w, http.StatusUnauthorized, "Unauthorized")
		return
	}

	var body struct {
		SessionID string             `json:"session_id"`
		TabID     string             `json:"tab_id"`
		Messages  []providers.Message `json:"messages"`
	}
	reader := http.MaxBytesReader(w, r.Body, int64(s.cfg.MaxBodyBytes))
	decoder := json.NewDecoder(reader)
	if err := decoder.Decode(&body); err != nil {
		var maxErr *http.MaxBytesError
		if errors.As(err, &maxErr) {
			writeErrors(w, http.StatusRequestEntityTooLarge, "Request body is too large.")
			return
		}
		writeErrors(w, http.StatusBadRequest, "Invalid request body.")
		return
	}
	if body.SessionID != claims.SessionID || body.TabID != claims.TabID {
		writeErrors(w, http.StatusUnauthorized, "Unauthorized")
		return
	}
	if messageErr := s.validateMessages(body.Messages); messageErr != "" {
		writeErrors(w, http.StatusUnprocessableEntity, messageErr)
		return
	}

	ctx, cancel := context.WithCancel(r.Context())
	defer cancel()

	setup, err := s.setup.Setup(ctx, body.SessionID)
	if err != nil {
		if ctx.Err() != nil {
			return
		}
		writeErrors(w, http.StatusServiceUnavailable, "The assistant is not available right now.")
		return
	}

	adapter, err := s.adapters(setup.Provider)
	if err != nil {
		writeErrors(w, http.StatusBadGateway, "The assistant is unavailable right now.")
		return
	}

	entry := s.registerStream(claims.Sub, cancel)
	defer s.releaseStream(claims.Sub, entry)

	writer, err := sse.New(w)
	if err != nil {
		writeErrors(w, http.StatusInternalServerError, "Could not start the stream.")
		return
	}

	out := make(chan providers.Chunk, 8)
	errCh := make(chan error, 1)
	go func() {
		defer close(out)
		errCh <- adapter.Stream(ctx, setup, body.Messages, out)
	}()

	done := false
	var heartbeat <-chan time.Time
	if s.cfg.HeartbeatInterval > 0 {
		ticker := time.NewTicker(s.cfg.HeartbeatInterval)
		defer ticker.Stop()
		heartbeat = ticker.C
	}

	for {
		select {
		case <-ctx.Done():
			return
		case chunk, ok := <-out:
			if !ok {
				if !done {
					_ = writer.Event(providers.Chunk{Error: "The assistant is unavailable right now.", Done: true})
				}
				return
			}
			if err := writer.Event(chunk); err != nil {
				return
			}
			if chunk.Done {
				done = true
				return
			}
		case <-heartbeat:
			_ = writer.Comment("ping")
		}
	}
}

func (s *Server) verifyBearer(r *http.Request) (token.Claims, error) {
	header := strings.TrimSpace(r.Header.Get("Authorization"))
	if !strings.HasPrefix(header, "Bearer ") {
		return token.Claims{}, token.ErrInvalidToken
	}
	return token.Verify(strings.TrimSpace(strings.TrimPrefix(header, "Bearer ")), s.cfg.StreamJWTSecret, time.Now())
}

func (s *Server) validateMessages(messages []providers.Message) string {
	if len(messages) == 0 || len(messages) > s.cfg.MaxMessages {
		return "Invalid message count."
	}
	total := 0
	for _, message := range messages {
		role := strings.ToLower(strings.TrimSpace(message.Role))
		if role != "user" && role != "ai" && role != "assistant" && role != "model" {
			return "Unsupported message role."
		}
		if strings.TrimSpace(message.Text) == "" {
			return "Messages cannot be empty."
		}
		length := utf8.RuneCountInString(message.Text)
		if length > s.cfg.MaxMessageChars {
			return "A message is too long."
		}
		total += length
	}
	if total > s.cfg.MaxTotalChars {
		return "The conversation is too long."
	}
	if strings.ToLower(strings.TrimSpace(messages[len(messages)-1].Role)) != "user" {
		return "The last message must be from the user."
	}
	return ""
}

func (s *Server) applyCORS(w http.ResponseWriter, r *http.Request) bool {
	origin := r.Header.Get("Origin")
	if origin == "" {
		return true
	}
	if !s.cfg.OriginAllowed(origin) {
		writeErrors(w, http.StatusForbidden, "Origin not allowed.")
		return false
	}
	w.Header().Set("Access-Control-Allow-Origin", origin)
	w.Header().Set("Vary", "Origin")
	w.Header().Set("Access-Control-Allow-Methods", "POST, OPTIONS")
	w.Header().Set("Access-Control-Allow-Headers", "Authorization, Content-Type")
	return true
}

func (s *Server) registerStream(sub string, cancel context.CancelFunc) *streamEntry {
	s.mu.Lock()
	defer s.mu.Unlock()
	if previous, ok := s.streams[sub]; ok {
		previous.cancel()
	}
	entry := &streamEntry{cancel: cancel}
	s.streams[sub] = entry
	return entry
}

func (s *Server) releaseStream(sub string, entry *streamEntry) {
	s.mu.Lock()
	defer s.mu.Unlock()
	if current, ok := s.streams[sub]; ok && current == entry {
		delete(s.streams, sub)
	}
}

func writeErrors(w http.ResponseWriter, status int, message string) {
	w.Header().Set("Content-Type", "application/json")
	w.WriteHeader(status)
	_ = json.NewEncoder(w).Encode(map[string]any{"errors": []string{message}})
}
