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

func ingestStreamApp(t *testing.T, ingestStatus int, captured map[string]string) *app {
	t.Helper()

	gemini := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, _ *http.Request) {
		w.Header().Set("Content-Type", "text/event-stream")
		_, _ = io.WriteString(w, "data: {\"candidates\":[{\"content\":{\"parts\":[{\"text\":\"Hello\"}]}}]}\n\n")
	}))
	t.Cleanup(gemini.Close)

	rails := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		switch r.URL.Path {
		case "/internal/ai/chat_authorize":
			_, _ = w.Write([]byte(`{"employee_id":"employee-1","company_id":"company-1","conversation_id":"conversation-1"}`))
		case "/internal/ai/runtime_config":
			w.Header().Set("Content-Type", "application/json")
			_, _ = w.Write([]byte(runtimeConfigJSON(gemini.URL, "key-1")))
		case "/internal/ai/chat_messages":
			var body struct {
				Content string `json:"content"`
			}
			_ = json.NewDecoder(r.Body).Decode(&body)
			captured["content"] = body.Content
			captured["internal"] = r.Header.Get("X-Internal-Auth")
			captured["authorization"] = r.Header.Get("Authorization")
			w.WriteHeader(ingestStatus)
			_, _ = w.Write([]byte(`{}`))
		default:
			http.NotFound(w, r)
		}
	}))
	t.Cleanup(rails.Close)

	return newApp(testConfigWithRails(rails.URL))
}

func TestStreamReportsLastUserMessageToRails(t *testing.T) {
	captured := map[string]string{}
	application := ingestStreamApp(t, http.StatusAccepted, captured)

	recorder := streamRequest(t, application, `{"messages":[{"role":"user","content":"One"},{"role":"assistant","content":"Two"},{"role":"user","content":"Three"}]}`)

	if recorder.Code != http.StatusOK {
		t.Fatalf("status = %d, body = %s", recorder.Code, recorder.Body.String())
	}
	if captured["content"] != "Three" {
		t.Fatalf("ingested content = %q, want last user message", captured["content"])
	}
	if captured["internal"] != "internal" {
		t.Fatalf("internal secret = %q", captured["internal"])
	}
	if !strings.HasPrefix(captured["authorization"], "Bearer ") {
		t.Fatalf("authorization = %q", captured["authorization"])
	}
}

func TestStreamStillAnswersWhenIngestFails(t *testing.T) {
	captured := map[string]string{}
	application := ingestStreamApp(t, http.StatusInternalServerError, captured)

	recorder := streamRequest(t, application, `{"messages":[{"role":"user","content":"Hi"}]}`)

	if recorder.Code != http.StatusOK {
		t.Fatalf("status = %d, body = %s", recorder.Code, recorder.Body.String())
	}
	if !strings.Contains(recorder.Body.String(), `"done":true`) {
		t.Fatalf("body = %s, want completed stream despite ingest failure", recorder.Body.String())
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

const testHelpCenterDoc = `---
id: system-help-center
title: Help Center
kind: sidebar
group: System
sidebar_item: Help Center
mobile: web-only
last_verified: '2026-12-09'
---

# Help Center

Contact support here.
`

// twoTurnPrompts streams a first question (selector picks hr-shifts) and a
// vague follow-up whose selector stub picks only the Help Center. It returns
// the answer system prompt and stacked content count captured per turn.
func twoTurnPrompts(t *testing.T, followUp bool) (prompts []string, contents []int) {
	t.Helper()

	selectorCalls := 0
	gemini := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		switch {
		case strings.HasSuffix(r.URL.Path, ":generateContent"):
			selectorCalls++
			w.Header().Set("Content-Type", "application/json")
			if selectorCalls == 1 {
				_, _ = w.Write([]byte(geminiTextResponse(`{"ids":["hr-shifts"],"follow_up":false}`)))
			} else {
				flag := "false"
				if followUp {
					flag = "true"
				}
				_, _ = w.Write([]byte(geminiTextResponse(`{"ids":["system-help-center"],"follow_up":` + flag + `}`)))
			}
		case strings.HasSuffix(r.URL.Path, ":streamGenerateContent"):
			var captured geminiRequest
			_ = json.NewDecoder(r.Body).Decode(&captured)
			prompt := ""
			if captured.SystemInstruction != nil {
				prompt = captured.SystemInstruction.Parts[0].Text
			}
			prompts = append(prompts, prompt)
			contents = append(contents, len(captured.Contents))
			w.Header().Set("Content-Type", "text/event-stream")
			_, _ = io.WriteString(w, "data: {\"candidates\":[{\"content\":{\"parts\":[{\"text\":\"Hello\"}]}}]}\n\n")
		default:
			http.NotFound(w, r)
		}
	}))
	defer gemini.Close()

	rails := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		switch r.URL.Path {
		case "/internal/ai/chat_authorize":
			_, _ = w.Write([]byte(`{"employee_id":"employee-1","company_id":"company-1","conversation_id":"conversation-1"}`))
		case "/internal/ai/runtime_config":
			w.Header().Set("Content-Type", "application/json")
			_, _ = w.Write([]byte(runtimeConfigJSON(gemini.URL, "key-1")))
		case "/internal/ai/chat_messages":
			w.WriteHeader(http.StatusAccepted)
			_, _ = w.Write([]byte(`{}`))
		default:
			http.NotFound(w, r)
		}
	}))
	defer rails.Close()

	config := testConfigWithRails(rails.URL)
	config.maxMessages = 10
	config.maxChars = 10_000
	files := testCorpusFiles()
	files["pages/system/help-center.md"] = testHelpCenterDoc
	config.docsDir = writeCorpus(t, files)
	application := newApp(config)

	first := streamRequest(t, application, `{"messages":[{"role":"user","content":"How do shifts work?"}]}`)
	if first.Code != http.StatusOK {
		t.Fatalf("first status = %d, body = %s", first.Code, first.Body.String())
	}

	second := streamRequest(t, application, `{"messages":[{"role":"user","content":"How do shifts work?"},{"role":"assistant","content":"Shifts are planned in HR."},{"role":"user","content":"can you tell me more about it"}]}`)
	if second.Code != http.StatusOK {
		t.Fatalf("second status = %d, body = %s", second.Code, second.Body.String())
	}

	if len(prompts) != 2 {
		t.Fatalf("captured turns = %d, want 2", len(prompts))
	}

	return prompts, contents
}

func TestStreamCarriesForwardSelectionOnFollowUpDeflection(t *testing.T) {
	prompts, contents := twoTurnPrompts(t, true)

	if contents[1] != 3 {
		t.Fatalf("second answer contents = %d, want the full stacked history (3)", contents[1])
	}
	if !strings.Contains(prompts[0], "## Documentation: HR: shifts & attendance") {
		t.Fatalf("first prompt missing the shifts page:\n%s", prompts[0])
	}
	if !strings.Contains(prompts[1], "## Documentation: HR: shifts & attendance") {
		t.Fatalf("follow-up prompt lost the previous topic:\n%s", prompts[1])
	}
	if strings.Contains(prompts[1], "Contact support here.") {
		t.Fatal("follow-up prompt routed to the Help Center page instead of carrying the topic forward")
	}
}

func TestStreamDoesNotCarryForwardWhenNotFollowUp(t *testing.T) {
	prompts, _ := twoTurnPrompts(t, false)

	if !strings.Contains(prompts[1], "Contact support here.") {
		t.Fatal("non-follow-up turn lost its explicit Help Center selection")
	}
	if strings.Contains(prompts[1], "## Documentation: HR: shifts & attendance") {
		t.Fatal("non-follow-up turn wrongly carried the previous topic forward")
	}
}

func TestCarryForwardHelpers(t *testing.T) {
	deflection := []struct {
		entries []CatalogEntry
		want    bool
	}{
		{nil, false},
		{[]CatalogEntry{{ID: "system-help-center"}}, true},
		{[]CatalogEntry{{ID: "system-help-center"}, {ID: "system-faq"}}, true},
		{[]CatalogEntry{{ID: "system-help-center"}, {ID: "a-page"}}, false},
		{[]CatalogEntry{{ID: "a-page"}}, false},
	}
	for _, tc := range deflection {
		if got := isDeflectionSelection(tc.entries); got != tc.want {
			t.Errorf("isDeflectionSelection(%v) = %v, want %v", selectedIDs(tc.entries), got, tc.want)
		}
	}

	if hasAssistantTurn([]Message{{Role: "user", Content: "Hi"}}) {
		t.Error("hasAssistantTurn true for a first exchange")
	}
	if !hasAssistantTurn([]Message{{Role: "user", Content: "Hi"}, {Role: "assistant", Content: "Hello"}}) {
		t.Error("hasAssistantTurn false after an assistant turn")
	}
}
