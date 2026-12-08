package main

import (
	"net/http"
	"net/http/httptest"
	"strings"
	"testing"
	"time"
)

func testConfig() appConfig {
	return appConfig{
		port:           "0",
		allowedOrigin:  "http://localhost:3000",
		tokenSecret:    "secret",
		internalSecret: "internal",
		railsURL:       "http://127.0.0.1:1",
		maxBodyBytes:   64 << 10,
		maxMessages:    3,
		maxChars:       20,
		streamTimeout:  time.Second,
	}
}

func TestValidMessagesAcceptsUserAndAssistant(t *testing.T) {
	messages, err := newApp(testConfig()).validMessages([]Message{
		{Role: "user", Content: "Hi"},
		{Role: "assistant", Content: "Hello"},
	})
	if err != nil {
		t.Fatalf("validMessages: %v", err)
	}

	if len(messages) != 2 {
		t.Fatalf("messages = %d", len(messages))
	}
}

func TestValidMessagesRejectsBadInput(t *testing.T) {
	application := newApp(testConfig())

	cases := []struct {
		name     string
		messages []Message
	}{
		{name: "empty", messages: nil},
		{name: "too many", messages: []Message{
			{Role: "user", Content: "1"},
			{Role: "user", Content: "2"},
			{Role: "user", Content: "3"},
			{Role: "user", Content: "4"},
		}},
		{name: "bad role", messages: []Message{{Role: "system", Content: "Hi"}}},
		{name: "blank text", messages: []Message{{Role: "user", Content: "  "}}},
		{name: "too long", messages: []Message{{Role: "user", Content: strings.Repeat("x", 21)}}},
	}

	for _, testCase := range cases {
		t.Run(testCase.name, func(t *testing.T) {
			if _, err := application.validMessages(testCase.messages); err == nil {
				t.Fatal("expected validation error")
			}
		})
	}
}

func TestStreamGuardAllowsOneStreamPerUser(t *testing.T) {
	guard := newStreamGuard()

	if !guard.acquire("user-1") {
		t.Fatal("first stream should acquire")
	}
	if guard.acquire("user-1") {
		t.Fatal("second stream should be rejected")
	}
	if !guard.acquire("user-2") {
		t.Fatal("another user should acquire")
	}

	guard.release("user-1")
	if !guard.acquire("user-1") {
		t.Fatal("released stream should be re-acquirable")
	}
}

func TestCORSRejectsUnknownOrigin(t *testing.T) {
	application := newApp(testConfig())
	recorder := httptest.NewRecorder()
	request := httptest.NewRequest(http.MethodPost, "/api/v1/chat/stream", strings.NewReader(`{}`))
	request.Header.Set("Origin", "http://evil.test")

	application.cors(http.HandlerFunc(func(http.ResponseWriter, *http.Request) {
		t.Fatal("handler should not run")
	})).ServeHTTP(recorder, request)

	if recorder.Code != http.StatusForbidden {
		t.Fatalf("status = %d", recorder.Code)
	}
}

func TestCORSAllowsPreflight(t *testing.T) {
	application := newApp(testConfig())
	recorder := httptest.NewRecorder()
	request := httptest.NewRequest(http.MethodOptions, "/api/v1/chat/stream", nil)
	request.Header.Set("Origin", "http://localhost:3000")

	application.cors(http.HandlerFunc(func(http.ResponseWriter, *http.Request) {})).ServeHTTP(recorder, request)

	if recorder.Code != http.StatusNoContent {
		t.Fatalf("status = %d", recorder.Code)
	}
	if recorder.Header().Get("Access-Control-Allow-Origin") != "http://localhost:3000" {
		t.Fatal("missing allow origin")
	}
}

func TestHandleStreamRejectsMissingToken(t *testing.T) {
	recorder := httptest.NewRecorder()
	request := httptest.NewRequest(http.MethodPost, "/api/v1/chat/stream", strings.NewReader(`{"messages":[]}`))

	newApp(testConfig()).handleStream(recorder, request)

	if recorder.Code != http.StatusUnauthorized {
		t.Fatalf("status = %d", recorder.Code)
	}
}
