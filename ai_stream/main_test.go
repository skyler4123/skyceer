package main

import (
	"encoding/json"
	"io"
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
		docsDir:        "",
		maxBodyBytes:   64 << 10,
		maxMessages:    3,
		maxChars:       20,
		streamTimeout:  time.Second,
	}
}

func streamToken(t *testing.T, application *app) string {
	t.Helper()
	return makeToken(t, application.config.tokenSecret, validClaims(time.Now()))
}

func streamRequest(t *testing.T, application *app, body string) *httptest.ResponseRecorder {
	t.Helper()

	recorder := httptest.NewRecorder()
	request := httptest.NewRequest(http.MethodPost, "/api/v1/chat/stream", strings.NewReader(body))
	request.Header.Set("Authorization", "Bearer "+streamToken(t, application))
	application.handleStream(recorder, request)

	return recorder
}

func TestStreamReturns503WhenConfigMissing(t *testing.T) {
	rails := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		switch r.URL.Path {
		case "/internal/ai/chat_authorize":
			_, _ = w.Write([]byte(`{"employee_id":"employee-1","company_id":"company-1"}`))
		case "/internal/ai/runtime_config":
			w.WriteHeader(http.StatusServiceUnavailable)
			_, _ = w.Write([]byte(`{"errors":["AI is not configured."]}`))
		default:
			http.NotFound(w, r)
		}
	}))
	defer rails.Close()

	application := newApp(testConfigWithRails(rails.URL))
	recorder := streamRequest(t, application, `{"messages":[{"role":"user","content":"Hi"}]}`)

	if recorder.Code != http.StatusServiceUnavailable {
		t.Fatalf("status = %d, body = %s", recorder.Code, recorder.Body.String())
	}
	if !strings.Contains(recorder.Body.String(), "not configured") {
		t.Fatalf("body = %s", recorder.Body.String())
	}
}

func TestStreamRejectsAuthorizeFailure(t *testing.T) {
	rails := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		if r.URL.Path != "/internal/ai/chat_authorize" {
			t.Errorf("unexpected path %s", r.URL.Path)
		}
		w.WriteHeader(http.StatusForbidden)
		_, _ = w.Write([]byte(`{"errors":["Your company is suspended. Please top up to continue."]}`))
	}))
	defer rails.Close()

	application := newApp(testConfigWithRails(rails.URL))
	recorder := streamRequest(t, application, `{"messages":[{"role":"user","content":"Hi"}]}`)

	if recorder.Code != http.StatusForbidden {
		t.Fatalf("status = %d, body = %s", recorder.Code, recorder.Body.String())
	}
	if !strings.Contains(recorder.Body.String(), "suspended") {
		t.Fatalf("body = %s", recorder.Body.String())
	}
}

func TestStreamUsesTheCorpusPrompt(t *testing.T) {
	var capturedRequest geminiRequest
	selectorHits := 0

	gemini := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		switch {
		case strings.HasSuffix(r.URL.Path, ":generateContent"):
			selectorHits++
			w.Header().Set("Content-Type", "application/json")
			_, _ = w.Write([]byte(geminiTextResponse(`{"ids":["hr-shifts"]}`)))
		case strings.HasSuffix(r.URL.Path, ":streamGenerateContent"):
			_ = json.NewDecoder(r.Body).Decode(&capturedRequest)
			w.Header().Set("Content-Type", "text/event-stream")
			_, _ = io.WriteString(w, "data: {\"candidates\":[{\"content\":{\"parts\":[{\"text\":\"Hello\"}]}}]}\n\n")
		default:
			http.NotFound(w, r)
		}
	}))
	defer gemini.Close()

	rails := httptest.NewServer(runtimeRails(gemini.URL, "key-1"))
	defer rails.Close()

	config := testConfigWithRails(rails.URL)
	config.docsDir = writeCorpus(t, testCorpusFiles())
	application := newApp(config)

	recorder := streamRequest(t, application, `{"messages":[{"role":"user","content":"How do shifts work?"}]}`)

	if recorder.Code != http.StatusOK {
		t.Fatalf("status = %d, body = %s", recorder.Code, recorder.Body.String())
	}
	if !strings.Contains(recorder.Body.String(), `"text":"Hello"`) || !strings.Contains(recorder.Body.String(), `"done":true`) {
		t.Fatalf("body = %s", recorder.Body.String())
	}
	if selectorHits != 1 {
		t.Fatalf("selector hits = %d, want 1", selectorHits)
	}

	prompt := ""
	if capturedRequest.SystemInstruction != nil {
		prompt = capturedRequest.SystemInstruction.Parts[0].Text
	}
	if !strings.Contains(prompt, "Always answer from the documentation.") {
		t.Fatalf("prompt is missing the base rules:\n%s", prompt)
	}
	if !strings.Contains(prompt, "## Documentation: HR: shifts & attendance (HR > Shifts)") {
		t.Fatalf("prompt is missing the selected page:\n%s", prompt)
	}
}

func TestStreamRefreshesConfigOnUnauthorized(t *testing.T) {
	streamKeys := []string{}
	streamAttempts := 0

	gemini := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		switch {
		case strings.HasSuffix(r.URL.Path, ":generateContent"):
			_, _ = w.Write([]byte(geminiTextResponse(`{"ids":[]}`)))
		case strings.HasSuffix(r.URL.Path, ":streamGenerateContent"):
			streamAttempts++
			streamKeys = append(streamKeys, r.Header.Get("x-goog-api-key"))
			if streamAttempts == 1 {
				w.WriteHeader(http.StatusUnauthorized)
				return
			}
			w.Header().Set("Content-Type", "text/event-stream")
			_, _ = io.WriteString(w, "data: {\"candidates\":[{\"content\":{\"parts\":[{\"text\":\"Hello\"}]}}]}\n\n")
		}
	}))
	defer gemini.Close()

	runtimeHits := 0
	rails := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		switch r.URL.Path {
		case "/internal/ai/chat_authorize":
			_, _ = w.Write([]byte(`{"employee_id":"employee-1","company_id":"company-1"}`))
		case "/internal/ai/runtime_config":
			runtimeHits++
			key := "key-1"
			if runtimeHits > 1 {
				key = "key-2"
			}
			w.Header().Set("Content-Type", "application/json")
			_, _ = w.Write([]byte(runtimeConfigJSON(gemini.URL, key)))
		}
	}))
	defer rails.Close()

	config := testConfigWithRails(rails.URL)
	config.docsDir = writeCorpus(t, testCorpusFiles())
	application := newApp(config)

	recorder := streamRequest(t, application, `{"messages":[{"role":"user","content":"Hi"}]}`)

	if recorder.Code != http.StatusOK {
		t.Fatalf("status = %d, body = %s", recorder.Code, recorder.Body.String())
	}
	if streamAttempts != 2 {
		t.Fatalf("stream attempts = %d, want 2", streamAttempts)
	}
	if runtimeHits != 2 {
		t.Fatalf("runtime pulls = %d, want 2", runtimeHits)
	}
	if len(streamKeys) != 2 || streamKeys[0] != "key-1" || streamKeys[1] != "key-2" {
		t.Fatalf("keys = %v", streamKeys)
	}
}

func testConfigWithRails(railsURL string) appConfig {
	config := testConfig()
	config.railsURL = railsURL
	return config
}

func runtimeConfigJSON(geminiURL, key string) string {
	return `{"provider":"gemini","model":"gemini-test","api_key":"` + key + `",` +
		`"base_url":"` + geminiURL + `","max_output_tokens":128,"temperature":0.5}`
}

func runtimeRails(geminiURL, key string) http.HandlerFunc {
	return func(w http.ResponseWriter, r *http.Request) {
		switch r.URL.Path {
		case "/internal/ai/chat_authorize":
			_, _ = w.Write([]byte(`{"employee_id":"employee-1","company_id":"company-1"}`))
		case "/internal/ai/runtime_config":
			w.Header().Set("Content-Type", "application/json")
			_, _ = w.Write([]byte(runtimeConfigJSON(geminiURL, key)))
		default:
			http.NotFound(w, r)
		}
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

func TestStreamGuardAllowsOneStreamPerEmployee(t *testing.T) {
	guard := newStreamGuard()

	if !guard.acquire("employee-1") {
		t.Fatal("first stream should acquire")
	}
	if guard.acquire("employee-1") {
		t.Fatal("second stream should be rejected")
	}
	if !guard.acquire("employee-2") {
		t.Fatal("another employee should acquire")
	}

	guard.release("employee-1")
	if !guard.acquire("employee-1") {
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
