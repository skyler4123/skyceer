package main

import (
	"context"
	"crypto/subtle"
	"fmt"
	"net/http"
	"time"
)

// StatusResponse is the key-free view the Rails admin page reads. It reports the
// cached provider config, the loaded corpus, and the last answer's token usage.
type StatusResponse struct {
	Provider          string         `json:"provider"`
	Model             string         `json:"model"`
	Configured        bool           `json:"configured"`
	KeyFingerprint    string         `json:"key_fingerprint"`
	ConfigRefreshedAt *time.Time     `json:"config_refreshed_at,omitempty"`
	LastError         string         `json:"last_error,omitempty"`
	Corpus            CatalogSummary `json:"corpus"`
	CorpusLoadedAt    *time.Time     `json:"corpus_loaded_at,omitempty"`
	CorpusError       string         `json:"corpus_error,omitempty"`
	LastUsage         *Usage         `json:"last_usage,omitempty"`
	UptimeSeconds     int64          `json:"uptime_seconds"`
}

// CheckResponse is the live provider check. valid=false is data, not a transport
// error: the admin page renders the message and stays on the page.
type CheckResponse struct {
	Valid          bool        `json:"valid"`
	Message        string      `json:"message"`
	CheckedAt      time.Time   `json:"checked_at"`
	KeyFingerprint string      `json:"key_fingerprint"`
	Models         []ModelInfo `json:"models"`
}

func (a *app) handleStatus(w http.ResponseWriter, r *http.Request) {
	if r.Method != http.MethodGet {
		w.Header().Set("Allow", http.MethodGet)
		a.writeJSON(w, http.StatusMethodNotAllowed, apiError{Errors: []string{"Method not allowed."}})
		return
	}

	if !a.internalAuthorized(r) {
		a.writeJSON(w, http.StatusUnauthorized, apiError{Errors: []string{"Unauthorized."}})
		return
	}

	snapshot := a.configCache.Snapshot()
	status := StatusResponse{
		Provider:       snapshot.Provider,
		Model:          snapshot.Model,
		Configured:     snapshot.Configured,
		KeyFingerprint: snapshot.Fingerprint,
		LastError:      snapshot.LastError,
		Corpus:         a.knowledge.summary(),
		CorpusError:    a.knowledge.errorText(),
		LastUsage:      a.lastReportedUsage(),
		UptimeSeconds:  int64(time.Since(a.startedAt).Seconds()),
	}

	if !snapshot.RefreshedAt.IsZero() {
		refreshed := snapshot.RefreshedAt.UTC()
		status.ConfigRefreshedAt = &refreshed
	}
	if corpus, _ := a.knowledge.snapshot(); corpus != nil {
		loaded := corpus.LoadedAt.UTC()
		status.CorpusLoadedAt = &loaded
	}

	a.writeJSON(w, http.StatusOK, status)
}

func (a *app) handleCheck(w http.ResponseWriter, r *http.Request) {
	if r.Method != http.MethodPost {
		w.Header().Set("Allow", http.MethodPost)
		a.writeJSON(w, http.StatusMethodNotAllowed, apiError{Errors: []string{"Method not allowed."}})
		return
	}

	if !a.internalAuthorized(r) {
		a.writeJSON(w, http.StatusUnauthorized, apiError{Errors: []string{"Unauthorized."}})
		return
	}

	ctx, cancel := context.WithTimeout(r.Context(), 20*time.Second)
	defer cancel()

	checkedAt := time.Now().UTC()
	config, err := a.configCache.ForceRefresh(ctx)
	if err != nil {
		_, message := providerStatus(err)
		a.writeJSON(w, http.StatusOK, CheckResponse{Valid: false, Message: message, CheckedAt: checkedAt})
		return
	}

	models, err := listGeminiModels(ctx, config)
	if err != nil {
		a.writeJSON(w, http.StatusOK, CheckResponse{
			Valid:          false,
			Message:        err.Error(),
			CheckedAt:      checkedAt,
			KeyFingerprint: config.Fingerprint,
			Models:         []ModelInfo{},
		})
		return
	}

	a.writeJSON(w, http.StatusOK, CheckResponse{
		Valid:          true,
		Message:        fmt.Sprintf("Connected. %d %s available.", len(models), pluralize(len(models), "model")),
		CheckedAt:      checkedAt,
		KeyFingerprint: config.Fingerprint,
		Models:         models,
	})
}

func (a *app) internalAuthorized(r *http.Request) bool {
	provided := r.Header.Get("X-Internal-Auth")
	expected := a.config.internalSecret
	if expected == "" {
		return false
	}

	return subtle.ConstantTimeCompare([]byte(provided), []byte(expected)) == 1
}

func pluralize(count int, word string) string {
	if count == 1 {
		return word
	}

	return word + "s"
}
