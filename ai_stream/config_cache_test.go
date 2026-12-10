package main

import (
	"context"
	"encoding/json"
	"net/http"
	"net/http/httptest"
	"strings"
	"testing"
	"time"
)

const runtimeConfigBody = `{
	"provider":"gemini",
	"model":"gemini-test",
	"api_key":"super-secret-key",
	"base_url":"https://example.test",
	"max_output_tokens":1024,
	"temperature":0.5,
	"config_version":"1a2b3c4d"
}`

func runtimeConfigServer(t *testing.T, hits *int, status *int, body *string) *httptest.Server {
	t.Helper()

	server := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		if r.URL.Path != "/internal/ai/runtime_config" {
			t.Errorf("path = %s", r.URL.Path)
		}
		if r.Header.Get("X-Internal-Auth") != "internal" {
			t.Errorf("internal secret = %q", r.Header.Get("X-Internal-Auth"))
		}
		if r.Header.Get("X-Config-Auth") != "stream-secret" {
			t.Errorf("config secret = %q", r.Header.Get("X-Config-Auth"))
		}

		*hits++
		if *status != http.StatusOK {
			w.WriteHeader(*status)
			_, _ = w.Write([]byte(`{"errors":["AI is not configured."]}`))
			return
		}

		w.Header().Set("Content-Type", "application/json")
		_, _ = w.Write([]byte(*body))
	}))

	t.Cleanup(server.Close)
	return server
}

func TestConfigCachePullsOnceWithinTTL(t *testing.T) {
	hits := 0
	status := http.StatusOK
	body := runtimeConfigBody
	server := runtimeConfigServer(t, &hits, &status, &body)

	cache := NewConfigCache(NewControlPlane(server.URL, "internal", "stream-secret"), time.Minute)

	config, err := cache.Get(context.Background())
	if err != nil {
		t.Fatalf("Get: %v", err)
	}
	if config.APIKey != "super-secret-key" || config.Model != "gemini-test" || config.Fingerprint != "1a2b3c4d" {
		t.Fatalf("config = %+v", config)
	}

	if _, err := cache.Get(context.Background()); err != nil {
		t.Fatalf("second Get: %v", err)
	}
	if hits != 1 {
		t.Fatalf("hits = %d, want 1", hits)
	}
}

func TestConfigCacheRefreshesAfterTTL(t *testing.T) {
	hits := 0
	status := http.StatusOK
	body := runtimeConfigBody
	server := runtimeConfigServer(t, &hits, &status, &body)

	cache := NewConfigCache(NewControlPlane(server.URL, "internal", "stream-secret"), time.Minute)
	now := time.Date(2026, 1, 1, 0, 0, 0, 0, time.UTC)
	cache.now = func() time.Time { return now }

	if _, err := cache.Get(context.Background()); err != nil {
		t.Fatalf("Get: %v", err)
	}

	now = now.Add(59 * time.Second)
	if _, err := cache.Get(context.Background()); err != nil {
		t.Fatalf("Get within TTL: %v", err)
	}
	if hits != 1 {
		t.Fatalf("hits within TTL = %d, want 1", hits)
	}

	now = now.Add(2 * time.Second)
	if _, err := cache.Get(context.Background()); err != nil {
		t.Fatalf("Get after TTL: %v", err)
	}
	if hits != 2 {
		t.Fatalf("hits after TTL = %d, want 2", hits)
	}
}

func TestConfigCacheForceRefresh(t *testing.T) {
	hits := 0
	status := http.StatusOK
	body := runtimeConfigBody
	server := runtimeConfigServer(t, &hits, &status, &body)

	cache := NewConfigCache(NewControlPlane(server.URL, "internal", "stream-secret"), time.Hour)
	if _, err := cache.Get(context.Background()); err != nil {
		t.Fatalf("Get: %v", err)
	}
	if _, err := cache.ForceRefresh(context.Background()); err != nil {
		t.Fatalf("ForceRefresh: %v", err)
	}
	if hits != 2 {
		t.Fatalf("hits = %d, want 2", hits)
	}
}

func TestConfigCacheKeepsLastConfigOnRefreshError(t *testing.T) {
	hits := 0
	status := http.StatusOK
	body := runtimeConfigBody
	server := runtimeConfigServer(t, &hits, &status, &body)

	cache := NewConfigCache(NewControlPlane(server.URL, "internal", "stream-secret"), time.Minute)
	now := time.Date(2026, 1, 1, 0, 0, 0, 0, time.UTC)
	cache.now = func() time.Time { return now }

	if _, err := cache.Get(context.Background()); err != nil {
		t.Fatalf("Get: %v", err)
	}

	status = http.StatusServiceUnavailable
	now = now.Add(2 * time.Minute)

	config, err := cache.Get(context.Background())
	if err != nil {
		t.Fatalf("Get with a stale config should not fail: %v", err)
	}
	if config.APIKey != "super-secret-key" {
		t.Fatalf("config = %+v", config)
	}

	snapshot := cache.Snapshot()
	if snapshot.LastError == "" {
		t.Fatal("snapshot has no last error")
	}
	if !snapshot.Configured {
		t.Fatal("snapshot lost the configured state")
	}
}

func TestConfigCacheReturnsErrorWhenNeverConfigured(t *testing.T) {
	hits := 0
	status := http.StatusServiceUnavailable
	body := runtimeConfigBody
	server := runtimeConfigServer(t, &hits, &status, &body)

	cache := NewConfigCache(NewControlPlane(server.URL, "internal", "stream-secret"), time.Minute)
	if _, err := cache.Get(context.Background()); err == nil {
		t.Fatal("expected an error when no config was ever pulled")
	}
}

func TestConfigCacheFingerprintIsNeverTheKey(t *testing.T) {
	hits := 0
	status := http.StatusOK
	body := `{
		"provider":"gemini","model":"gemini-test","api_key":"super-secret-key",
		"base_url":"https://example.test","max_output_tokens":1024,"temperature":0.5
	}`
	server := runtimeConfigServer(t, &hits, &status, &body)

	cache := NewConfigCache(NewControlPlane(server.URL, "internal", "stream-secret"), time.Minute)
	config, err := cache.Get(context.Background())
	if err != nil {
		t.Fatalf("Get: %v", err)
	}

	want := fingerprint("super-secret-key")
	if config.Fingerprint != want {
		t.Fatalf("fingerprint = %q, want %q", config.Fingerprint, want)
	}

	encoded, err := json.Marshal(cache.Snapshot())
	if err != nil {
		t.Fatalf("marshal snapshot: %v", err)
	}
	if strings.Contains(string(encoded), "super-secret-key") {
		t.Fatalf("snapshot leaks the key: %s", encoded)
	}
}
