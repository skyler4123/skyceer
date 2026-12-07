package controlplane

import (
	"context"
	"crypto/hmac"
	"crypto/sha256"
	"encoding/hex"
	"encoding/json"
	"errors"
	"net/http"
	"net/http/httptest"
	"sync/atomic"
	"testing"
	"time"

	"skyceer/ai_streamer/internal/providers"
)

func signature(secret, timestamp, method, path, body string) string {
	digest := sha256.Sum256([]byte(body))
	mac := hmac.New(sha256.New, []byte(secret))
	mac.Write([]byte(timestamp + "\n" + method + "\n" + path + "\n" + hex.EncodeToString(digest[:])))
	return hex.EncodeToString(mac.Sum(nil))
}

func TestSetupSignsTheRequestAndCaches(t *testing.T) {
	var calls int32
	server := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		atomic.AddInt32(&calls, 1)
		if r.URL.Path != "/internal/ai/sessions/session-1" {
			t.Errorf("path = %q", r.URL.Path)
		}
		timestamp := r.Header.Get("X-Internal-Timestamp")
		expected := signature("internal-secret", timestamp, http.MethodGet, r.URL.Path, "")
		if got := r.Header.Get("X-Internal-Signature"); got != expected {
			t.Errorf("signature = %q, want %q", got, expected)
		}
		w.Header().Set("Content-Type", "application/json")
		_ = json.NewEncoder(w).Encode(providers.SessionSetup{
			SessionID: "session-1", Provider: "gemini", Model: "gemini-4-hydrogen",
			APIKey: "key", RAGStoreID: "fileSearchStores/test",
		})
	}))
	defer server.Close()

	client := New(server.URL, "internal-secret", time.Minute)
	setup, err := client.Setup(context.Background(), "session-1")
	if err != nil {
		t.Fatalf("Setup: %v", err)
	}
	if setup.Provider != "gemini" || setup.RAGStoreID != "fileSearchStores/test" {
		t.Fatalf("setup = %+v", setup)
	}
	if _, err := client.Setup(context.Background(), "session-1"); err != nil {
		t.Fatalf("second Setup: %v", err)
	}
	if got := atomic.LoadInt32(&calls); got != 1 {
		t.Fatalf("expected one cached call, got %d", got)
	}
}

func TestSetupReturnsNotConfiguredOn503(t *testing.T) {
	server := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		w.Header().Set("Content-Type", "application/json")
		w.WriteHeader(http.StatusServiceUnavailable)
		_, _ = w.Write([]byte(`{"errors":["The assistant is not available right now."]}`))
	}))
	defer server.Close()

	client := New(server.URL, "internal-secret", time.Minute)
	_, err := client.Setup(context.Background(), "session-1")
	if !errors.Is(err, ErrNotConfigured) {
		t.Fatalf("error = %v", err)
	}
}

func TestSetupReturnsGenericErrorOn401(t *testing.T) {
	server := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		w.WriteHeader(http.StatusUnauthorized)
		_, _ = w.Write([]byte(`{"errors":["Unauthorized"]}`))
	}))
	defer server.Close()

	client := New(server.URL, "internal-secret", time.Minute)
	_, err := client.Setup(context.Background(), "session-1")
	if err == nil || errors.Is(err, ErrNotConfigured) {
		t.Fatalf("error = %v", err)
	}
}
