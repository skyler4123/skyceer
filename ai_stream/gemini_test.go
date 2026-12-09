package main

import (
	"context"
	"encoding/json"
	"fmt"
	"net/http"
	"net/http/httptest"
	"strings"
	"testing"
	"time"
)

func geminiFixture(chunks ...map[string]any) string {
	var builder strings.Builder
	for _, chunk := range chunks {
		body, _ := json.Marshal(chunk)
		fmt.Fprintf(&builder, "data: %s\n\n", body)
	}

	return builder.String()
}

func textChunk(text string) map[string]any {
	return map[string]any{
		"candidates": []map[string]any{
			{
				"content": map[string]any{
					"parts": []map[string]any{{"text": text}},
				},
			},
		},
	}
}

func withNoRetryDelay(t *testing.T) {
	original := geminiRetrySleep
	geminiRetrySleep = func(time.Duration) {}
	t.Cleanup(func() { geminiRetrySleep = original })
}

func TestStreamGeminiRetriesConnectionFailure(t *testing.T) {
	attempts := 0
	server := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, _ *http.Request) {
		attempts++
		if attempts == 1 {
			hijacker, ok := w.(http.Hijacker)
			if !ok {
				t.Fatal("test server does not support hijacking")
			}
			connection, _, err := hijacker.Hijack()
			if err != nil {
				t.Fatalf("hijack: %v", err)
			}
			_ = connection.Close()
			return
		}

		w.Header().Set("Content-Type", "text/event-stream")
		_, _ = w.Write([]byte(geminiFixture(textChunk("Recovered"))))
	}))
	defer server.Close()

	withNoRetryDelay(t)
	setup := &SessionSetup{Model: "gemini-test", APIKey: "key", BaseURL: server.URL, MaxOutputTokens: 10}

	var text strings.Builder
	err := setup.streamGemini(context.Background(), []Message{{Role: "user", Content: "Hi"}}, func(chunk Chunk) error {
		text.WriteString(chunk.Text)
		return nil
	})
	if err != nil {
		t.Fatalf("streamGemini: %v", err)
	}
	if text.String() != "Recovered" {
		t.Fatalf("text = %q", text.String())
	}
	if attempts != 2 {
		t.Fatalf("attempts = %d, want 2", attempts)
	}
}

func TestStreamGeminiEmitsTextDeltas(t *testing.T) {
	var receivedBody map[string]any
	var receivedKey string

	server := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		receivedKey = r.Header.Get("x-goog-api-key")
		_ = json.NewDecoder(r.Body).Decode(&receivedBody)

		w.Header().Set("Content-Type", "text/event-stream")
		_, _ = w.Write([]byte(geminiFixture(
			textChunk("Hello "),
			map[string]any{
				"candidates": []map[string]any{
					{
						"content": map[string]any{
							"parts": []map[string]any{{"text": "thinking", "thought": true}},
						},
					},
				},
			},
			textChunk("world"),
		)))
	}))
	defer server.Close()

	setup := &SessionSetup{
		Provider:        "gemini",
		Model:           "gemini-test",
		APIKey:          "test-key",
		BaseURL:         server.URL,
		SystemPrompt:    "Be brief.",
		MaxOutputTokens: 128,
		Temperature:     0.4,
	}

	var text strings.Builder
	err := setup.streamGemini(context.Background(), []Message{
		{Role: "user", Content: "Hi"},
		{Role: "assistant", Content: "Hello"},
		{Role: "user", Content: "Again"},
	}, func(chunk Chunk) error {
		text.WriteString(chunk.Text)
		return nil
	})
	if err != nil {
		t.Fatalf("streamGemini: %v", err)
	}

	if text.String() != "Hello world" {
		t.Fatalf("text = %q", text.String())
	}
	if receivedKey != "test-key" {
		t.Fatalf("api key header = %q", receivedKey)
	}

	contents := receivedBody["contents"].([]any)
	if len(contents) != 3 {
		t.Fatalf("contents = %d", len(contents))
	}
	second := contents[1].(map[string]any)
	if second["role"] != "model" {
		t.Fatalf("assistant role mapped to %v", second["role"])
	}
	if receivedBody["systemInstruction"] == nil {
		t.Fatal("missing system instruction")
	}
}

func TestStreamGeminiReportsQuotaWithoutRetrying(t *testing.T) {
	attempts := 0
	server := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, _ *http.Request) {
		attempts++
		w.WriteHeader(http.StatusTooManyRequests)
		_, _ = w.Write([]byte(`{"error":{"message":"quota"}}`))
	}))
	defer server.Close()

	setup := &SessionSetup{Model: "gemini-test", APIKey: "key", BaseURL: server.URL, MaxOutputTokens: 10}

	err := setup.streamGemini(context.Background(), []Message{{Role: "user", Content: "Hi"}}, func(Chunk) error { return nil })
	if err == nil || !strings.Contains(err.Error(), "usage limit") {
		t.Fatalf("expected a usage limit error, got %v", err)
	}
	if attempts != 1 {
		t.Fatalf("quota errors must not be retried, attempts = %d", attempts)
	}
}

func TestStreamGeminiRetriesBusyProvider(t *testing.T) {
	attempts := 0
	server := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, _ *http.Request) {
		attempts++
		if attempts == 1 {
			w.WriteHeader(http.StatusServiceUnavailable)
			_, _ = w.Write([]byte(`{"error":{"message":"high demand"}}`))
			return
		}

		w.Header().Set("Content-Type", "text/event-stream")
		_, _ = w.Write([]byte(geminiFixture(textChunk("Recovered"))))
	}))
	defer server.Close()

	withNoRetryDelay(t)
	setup := &SessionSetup{Model: "gemini-test", APIKey: "key", BaseURL: server.URL, MaxOutputTokens: 10}

	var text strings.Builder
	err := setup.streamGemini(context.Background(), []Message{{Role: "user", Content: "Hi"}}, func(chunk Chunk) error {
		text.WriteString(chunk.Text)
		return nil
	})
	if err != nil {
		t.Fatalf("streamGemini: %v", err)
	}
	if text.String() != "Recovered" {
		t.Fatalf("text = %q", text.String())
	}
	if attempts != 2 {
		t.Fatalf("attempts = %d, want 2", attempts)
	}
}

func TestStreamGeminiReportsBusyAfterRetries(t *testing.T) {
	attempts := 0
	server := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, _ *http.Request) {
		attempts++
		w.WriteHeader(http.StatusServiceUnavailable)
		_, _ = w.Write([]byte(`{"error":{"message":"high demand"}}`))
	}))
	defer server.Close()

	withNoRetryDelay(t)
	setup := &SessionSetup{Model: "gemini-test", APIKey: "key", BaseURL: server.URL, MaxOutputTokens: 10}

	err := setup.streamGemini(context.Background(), []Message{{Role: "user", Content: "Hi"}}, func(Chunk) error { return nil })
	if err == nil || !strings.Contains(err.Error(), "busy") {
		t.Fatalf("expected a busy error, got %v", err)
	}
	if attempts != geminiMaxAttempts {
		t.Fatalf("attempts = %d, want %d", attempts, geminiMaxAttempts)
	}
}

func TestStreamGeminiRejectsBlockedPrompt(t *testing.T) {
	server := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, _ *http.Request) {
		_, _ = w.Write([]byte(`data: {"promptFeedback":{"blockReason":"SAFETY"}}`))
	}))
	defer server.Close()

	setup := &SessionSetup{Model: "gemini-test", APIKey: "key", BaseURL: server.URL, MaxOutputTokens: 10}

	err := setup.streamGemini(context.Background(), []Message{{Role: "user", Content: "Hi"}}, func(Chunk) error { return nil })
	if err == nil || !strings.Contains(err.Error(), "could not answer") {
		t.Fatalf("expected blocked prompt error, got %v", err)
	}
}

func TestStreamGeminiRejectsEmptyAnswer(t *testing.T) {
	server := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, _ *http.Request) {
		_, _ = w.Write([]byte(geminiFixture(map[string]any{"candidates": []any{}})))
	}))
	defer server.Close()

	setup := &SessionSetup{Model: "gemini-test", APIKey: "key", BaseURL: server.URL, MaxOutputTokens: 10}

	err := setup.streamGemini(context.Background(), []Message{{Role: "user", Content: "Hi"}}, func(Chunk) error { return nil })
	if err == nil || !strings.Contains(err.Error(), "no answer") {
		t.Fatalf("expected empty answer error, got %v", err)
	}
}
