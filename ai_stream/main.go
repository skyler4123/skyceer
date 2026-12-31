package main

import (
	"context"
	"encoding/json"
	"errors"
	"log"
	"net/http"
	"os"
	"os/signal"
	"strconv"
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
	docsDir        string
	reloadCorpus   bool
	configTTL      time.Duration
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

func envDuration(key string, fallback time.Duration) time.Duration {
	value := strings.TrimSpace(os.Getenv(key))
	if value == "" {
		return fallback
	}

	seconds, err := strconv.Atoi(value)
	if err != nil || seconds <= 0 {
		return fallback
	}

	return time.Duration(seconds) * time.Second
}

func loadConfig() appConfig {
	return appConfig{
		port:           envDefault("PORT", "4100"),
		allowedOrigin:  envDefault("ALLOWED_ORIGIN", "http://localhost:3000"),
		tokenSecret:    envDefault("AI_STREAM_TOKEN_SECRET", "local_ai_stream_token_secret_2026"),
		internalSecret: envDefault("AI_INTERNAL_SECRET", "local_ai_internal_secret_2026"),
		railsURL:       envDefault("RAILS_INTERNAL_URL", "http://host.docker.internal:3000"),
		docsDir:        envDefault("CHATBOT_DOCS_DIR", "docs/chatbot"),
		reloadCorpus:   envDefault("CHATBOT_RELOAD", "false") == "true",
		configTTL:      envDuration("AI_CONFIG_TTL", defaultConfigTTL),
		maxBodyBytes:   64 << 10,
		maxMessages:    40,
		maxChars:       20_000,
		streamTimeout:  5 * time.Minute,
	}
}

// knowledge holds the parsed corpus and its catalog. Development can reload
// them when a file changes; a broken edit keeps the last good copy.
type knowledge struct {
	mu       sync.RWMutex
	corpus   *Corpus
	catalog  *Catalog
	reload   bool
	degraded string
}

func newKnowledge(docsDir string, reload bool) *knowledge {
	state := &knowledge{reload: reload}
	if docsDir == "" {
		return state
	}

	corpus, err := LoadCorpus(docsDir)
	if err != nil {
		state.degraded = err.Error()
		log.Printf("ai stream corpus degraded: %v", err)
		return state
	}

	state.corpus = corpus
	state.catalog = BuildCatalog(corpus)
	log.Printf("ai stream corpus loaded version=%d files=%d", corpus.Version, len(corpus.Documents))

	return state
}

func (k *knowledge) snapshot() (*Corpus, *Catalog) {
	k.mu.RLock()
	corpus, catalog := k.corpus, k.catalog
	k.mu.RUnlock()

	if !k.reload || corpus == nil {
		return corpus, catalog
	}

	reloaded, changed := corpus.ReloadIfChanged()
	if !changed {
		return corpus, catalog
	}

	nextCatalog := BuildCatalog(reloaded)
	k.mu.Lock()
	k.corpus = reloaded
	k.catalog = nextCatalog
	k.mu.Unlock()
	log.Printf("ai stream corpus reloaded version=%d files=%d", reloaded.Version, len(reloaded.Documents))

	return reloaded, nextCatalog
}

func (k *knowledge) summary() CatalogSummary {
	k.mu.RLock()
	catalog := k.catalog
	k.mu.RUnlock()

	if catalog == nil {
		return CatalogSummary{}
	}

	return catalog.Summary()
}

func (k *knowledge) errorText() string {
	k.mu.RLock()
	defer k.mu.RUnlock()

	return k.degraded
}

// streamGuard keeps at most one active stream per employee on this instance. It is
// intentionally in-memory: production multi-instance coordination is a later
// work item (docs/AI_CHAT.md).
type streamGuard struct {
	mu     sync.Mutex
	active map[string]struct{}
}

func newStreamGuard() *streamGuard {
	return &streamGuard{active: make(map[string]struct{})}
}

func (g *streamGuard) acquire(employeeID string) bool {
	g.mu.Lock()
	defer g.mu.Unlock()

	if _, busy := g.active[employeeID]; busy {
		return false
	}

	g.active[employeeID] = struct{}{}
	return true
}

func (g *streamGuard) release(employeeID string) {
	g.mu.Lock()
	defer g.mu.Unlock()
	delete(g.active, employeeID)
}

// selectionMemory remembers, per conversation, the catalog ids selected for
// the previous turn. It lives only in this process's memory (like the stream
// lock and the config cache): nothing is persisted, a restart forgets it,
// and only doc ids are stored — never message content.
type selectionMemory struct {
	mu    sync.Mutex
	byKey map[string][]string
}

func newSelectionMemory() *selectionMemory {
	return &selectionMemory{byKey: map[string][]string{}}
}

func (m *selectionMemory) remember(key string, ids []string) {
	if key == "" || len(ids) == 0 {
		return
	}

	m.mu.Lock()
	defer m.mu.Unlock()
	m.byKey[key] = append([]string(nil), ids...)
}

func (m *selectionMemory) recall(key string) []string {
	if key == "" {
		return nil
	}

	m.mu.Lock()
	defer m.mu.Unlock()

	return append([]string(nil), m.byKey[key]...)
}

func selectedIDs(entries []CatalogEntry) []string {
	ids := make([]string, 0, len(entries))
	for _, entry := range entries {
		ids = append(ids, entry.ID)
	}

	return ids
}

func isDeflectionID(id string) bool {
	return id == "system-help-center" || id == "system-faq"
}

// isDeflectionSelection reports whether a selection consists only of the
// support pages — the signature of a follow-up routed by the assistant's own
// previous deflection instead of the user's topic.
func isDeflectionSelection(entries []CatalogEntry) bool {
	if len(entries) == 0 {
		return false
	}

	for _, entry := range entries {
		if !isDeflectionID(entry.ID) {
			return false
		}
	}

	return true
}

func nonDeflectionIDs(entries []CatalogEntry) []string {
	ids := []string{}
	for _, entry := range entries {
		if !isDeflectionID(entry.ID) {
			ids = append(ids, entry.ID)
		}
	}

	return ids
}

func hasAssistantTurn(messages []Message) bool {
	for _, message := range messages {
		if message.Role == "assistant" {
			return true
		}
	}

	return false
}

// selectionKey scopes carry-forward memory to one chat session. The verified
// conversation id is the namespace; staff/legacy tokens without one fall
// back to the employee.
func selectionKey(principal *Principal) string {
	if principal.ConversationID != "" {
		return "conv:" + principal.ConversationID
	}

	return "emp:" + principal.EmployeeID
}

type app struct {
	config       appConfig
	controlPlane *ControlPlane
	configCache  *ConfigCache
	knowledge    *knowledge
	streams      *streamGuard
	selections   *selectionMemory
	startedAt    time.Time

	usageMu   sync.Mutex
	lastUsage Usage
}

func newApp(config appConfig) *app {
	plane := NewControlPlane(config.railsURL, config.internalSecret, config.tokenSecret)

	return &app{
		config:       config,
		controlPlane: plane,
		configCache:  NewConfigCache(plane, config.configTTL),
		knowledge:    newKnowledge(config.docsDir, config.reloadCorpus),
		streams:      newStreamGuard(),
		selections:   newSelectionMemory(),
		startedAt:    time.Now(),
	}
}

func (a *app) routes() http.Handler {
	mux := http.NewServeMux()
	mux.HandleFunc("/healthz", func(w http.ResponseWriter, _ *http.Request) {
		w.Header().Set("Content-Type", "application/json")
		_, _ = w.Write([]byte(`{"status":"ok"}`))
	})
	mux.Handle("/api/v1/chat/stream", a.cors(http.HandlerFunc(a.handleStream)))
	mux.HandleFunc("/internal/ai/status", a.handleStatus)
	mux.HandleFunc("/internal/ai/check", a.handleCheck)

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

	if !a.streams.acquire(claims.EmployeeID) {
		a.writeJSON(w, http.StatusConflict, apiError{Errors: []string{"Another chat is already active. Wait for it to finish."}})
		return
	}
	defer a.streams.release(claims.EmployeeID)

	ctx, cancel := context.WithTimeout(r.Context(), a.config.streamTimeout)
	defer cancel()

	principal, err := a.controlPlane.Authorize(ctx, bearerToken(r))
	if err != nil {
		status, message := providerStatus(err)
		log.Printf("ai stream authorization failed employee=%s company=%s status=%d", claims.EmployeeID, claims.CompanyID, status)
		a.writeJSON(w, status, apiError{Errors: []string{message}})
		return
	}

	if question, ok := lastUserMessage(messages); ok {
		if err := a.controlPlane.RecordMessage(ctx, bearerToken(r), question); err != nil {
			status, _ := providerStatus(err)
			log.Printf("ai stream record message failed employee=%s company=%s status=%d", principal.EmployeeID, principal.CompanyID, status)
		}
	}

	config, err := a.configCache.Get(ctx)
	if err != nil {
		status, message := providerStatus(err)
		log.Printf("ai stream config failed employee=%s company=%s status=%d", claims.EmployeeID, claims.CompanyID, status)
		a.writeJSON(w, status, apiError{Errors: []string{message}})
		return
	}

	prompt := a.answerPrompt(ctx, principal, messages, config)

	setSSEHeaders(w)
	controller := http.NewResponseController(w)
	emitted := false
	emit := func(chunk Chunk) error {
		if chunk.Text != "" {
			emitted = true
		}
		return writeSSE(w, controller, chunk)
	}

	log.Printf("ai stream start employee=%s company=%s provider=%s messages=%d", principal.EmployeeID, principal.CompanyID, config.Provider, len(messages))

	if err := a.streamAnswer(ctx, config, prompt, messages, emit, &emitted); err != nil {
		if errors.Is(err, context.Canceled) || errors.Is(err, context.DeadlineExceeded) || ctx.Err() != nil {
			log.Printf("ai stream aborted employee=%s company=%s", principal.EmployeeID, principal.CompanyID)
			return
		}

		log.Printf("ai stream failed employee=%s company=%s: %v", principal.EmployeeID, principal.CompanyID, err)
		_ = emit(Chunk{Error: err.Error()})
		return
	}

	_ = emit(Chunk{Done: true})
}

// answerPrompt builds the documentation prompt. The selector runs only for a
// real question; a follow-up with no corpus falls back to the identity prompt
// rather than failing the stream. A selector-flagged follow-up whose fresh
// selection is empty or Help-Center-only carries the previous turn's
// selection forward (see carryForward).
func (a *app) answerPrompt(ctx context.Context, principal *Principal, messages []Message, config SessionConfig) string {
	corpus, catalog := a.knowledge.snapshot()
	if corpus == nil {
		return IdentityPrompt()
	}

	question := hasUserMessage(messages)
	entries := []CatalogEntry{}
	if question && catalog != nil {
		selector := &Selector{
			Model:   config.Model,
			APIKey:  config.APIKey,
			BaseURL: config.BaseURL,
			Timeout: selectorTimeout,
		}
		selection := selector.Select(ctx, messages, catalog)
		selected := catalog.ExpandCompanions(catalog.Fetch(selection.IDs))
		entries = a.carryForward(selectionKey(principal), messages, selection, selected, catalog)
	}

	return BuildPrompt(corpus, entries, question)
}

// carryForward remembers every substantive selection and, for a
// selector-flagged follow-up in an established conversation, substitutes the
// previous turn's ids when the fresh selection is empty or deflection-only.
// Empty/deflection-only selections are never remembered, so the memory
// cannot poison a later turn; a selector failure (flag absent) degrades to
// the plain selection, exactly as before.
func (a *app) carryForward(key string, messages []Message, selection Selection, selected []CatalogEntry, catalog *Catalog) []CatalogEntry {
	recalled := a.selections.recall(key)

	if len(selected) > 0 && !isDeflectionSelection(selected) {
		a.selections.remember(key, selectedIDs(selected))
	}

	if !selection.FollowUp || !hasAssistantTurn(messages) || len(recalled) == 0 {
		return selected
	}
	if len(selected) > 0 && !isDeflectionSelection(selected) {
		return selected
	}

	merged := append(append([]string(nil), recalled...), nonDeflectionIDs(selected)...)
	entries := catalog.ExpandCompanions(catalog.Fetch(merged))
	if len(entries) == 0 {
		return selected
	}

	log.Printf("[chatbot] carry-forward ids=%s", strings.Join(selectedIDs(entries), ","))
	return entries
}

// streamAnswer streams once, and on a provider 401/403 with nothing emitted it
// force-refreshes the cached config and retries once. That is how a rotated key
// becomes live without restarting the streamer.
func (a *app) streamAnswer(
	ctx context.Context,
	config SessionConfig,
	prompt string,
	messages []Message,
	emit func(Chunk) error,
	emitted *bool,
) error {
	setup := a.sessionSetup(config, prompt)

	err := setup.streamGemini(ctx, messages, emit)
	if err == nil || *emitted || !isProviderAuthError(err) {
		return err
	}

	refreshed, refreshErr := a.configCache.ForceRefresh(ctx)
	if refreshErr != nil {
		return err
	}

	log.Printf("ai stream refreshed provider config after an auth failure")

	return a.sessionSetup(refreshed, prompt).streamGemini(ctx, messages, emit)
}

func (a *app) sessionSetup(config SessionConfig, prompt string) *SessionSetup {
	return &SessionSetup{
		Provider:        config.Provider,
		Model:           config.Model,
		APIKey:          config.APIKey,
		BaseURL:         config.BaseURL,
		SystemPrompt:    prompt,
		MaxOutputTokens: config.MaxOutputTokens,
		Temperature:     config.Temperature,
		OnUsage:         a.recordUsage,
	}
}

func (a *app) recordUsage(usage Usage) {
	a.usageMu.Lock()
	defer a.usageMu.Unlock()
	a.lastUsage = usage
}

func (a *app) lastReportedUsage() *Usage {
	a.usageMu.Lock()
	defer a.usageMu.Unlock()

	if a.lastUsage.TotalTokens == 0 && a.lastUsage.InputTokens == 0 {
		return nil
	}

	usage := a.lastUsage
	return &usage
}

// lastUserMessage returns the newest user question in the validated
// history — the only message Rails stores. Assistant turns are never
// reported.
func lastUserMessage(messages []Message) (string, bool) {
	for i := len(messages) - 1; i >= 0; i-- {
		if messages[i].Role == "user" {
			return messages[i].Content, true
		}
	}
	return "", false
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
