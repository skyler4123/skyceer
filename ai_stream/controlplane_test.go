package main

import (
	"context"
	"encoding/json"
	"net/http"
	"net/http/httptest"
	"strings"
	"testing"
)

func TestControlPlaneFetchReturnsSetup(t *testing.T) {
	server := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		if r.Method != http.MethodPost {
			t.Errorf("method = %q", r.Method)
		}
		if r.Header.Get("Content-Type") != "application/json" {
			t.Errorf("content type = %q", r.Header.Get("Content-Type"))
		}
		if r.Header.Get("X-Internal-Auth") != "internal" {
			t.Errorf("internal secret = %q", r.Header.Get("X-Internal-Auth"))
		}
		if r.Header.Get("Authorization") != "Bearer token-1" {
			t.Errorf("authorization = %q", r.Header.Get("Authorization"))
		}

		var body struct {
			Messages []Message `json:"messages"`
		}
		if err := json.NewDecoder(r.Body).Decode(&body); err != nil {
			t.Errorf("decode body: %v", err)
		}
		if len(body.Messages) != 1 || body.Messages[0].Content != "Where do I manage roles?" {
			t.Errorf("messages = %+v", body.Messages)
		}

		w.Header().Set("Content-Type", "application/json")
		_, _ = w.Write([]byte(`{
			"provider":"gemini","model":"gemini-test","api_key":"key","base_url":"https://example.test",
			"system_prompt":"Be brief.","max_output_tokens":128,"temperature":0.5,
			"user_id":"user-1","company_id":"company-1"
		}`))
	}))
	defer server.Close()

	setup, err := NewControlPlane(server.URL, "internal", "stream-secret").Fetch(
		context.Background(),
		"token-1",
		[]Message{{Role: "user", Content: "Where do I manage roles?"}},
	)
	if err != nil {
		t.Fatalf("Fetch: %v", err)
	}

	if setup.Provider != "gemini" || setup.Model != "gemini-test" || setup.APIKey != "key" {
		t.Fatalf("unexpected setup: %+v", setup)
	}
}

func TestControlPlaneFetchPassesProviderErrorThrough(t *testing.T) {
	server := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, _ *http.Request) {
		w.WriteHeader(http.StatusServiceUnavailable)
		_, _ = w.Write([]byte(`{"errors":["AI is not configured."]}`))
	}))
	defer server.Close()

	_, err := NewControlPlane(server.URL, "internal", "stream-secret").Fetch(context.Background(), "token-1", nil)
	if err == nil || !strings.Contains(err.Error(), "not configured") {
		t.Fatalf("expected configured error, got %v", err)
	}

	status, message := providerStatus(err)
	if status != http.StatusServiceUnavailable || !strings.Contains(message, "not configured") {
		t.Fatalf("status=%d message=%q", status, message)
	}
}

func TestControlPlaneFetchRejectsIncompleteSetup(t *testing.T) {
	server := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, _ *http.Request) {
		_, _ = w.Write([]byte(`{"provider":"gemini","model":"m","base_url":"https://example.test"}`))
	}))
	defer server.Close()

	_, err := NewControlPlane(server.URL, "internal", "stream-secret").Fetch(context.Background(), "token-1", nil)
	if err == nil {
		t.Fatal("expected incomplete setup to be rejected")
	}
}
