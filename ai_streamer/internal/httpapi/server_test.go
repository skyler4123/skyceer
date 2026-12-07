package httpapi

import (
	"bufio"
	"bytes"
	"context"
	"crypto/hmac"
	"crypto/sha256"
	"encoding/base64"
	"encoding/json"
	"net/http"
	"net/http/httptest"
	"strings"
	"sync"
	"testing"
	"time"

	"skyceer/ai_streamer/internal/config"
	"skyceer/ai_streamer/internal/providers"
)

const testSecret = "test-jwt-secret"

func makeToken(claims map[string]any) string {
	header, _ := json.Marshal(map[string]string{"alg": "HS256", "typ": "JWT"})
	payload, _ := json.Marshal(claims)
	enc := func(b []byte) string { return base64.RawURLEncoding.EncodeToString(b) }
	unsigned := enc(header) + "." + enc(payload)
	mac := hmac.New(sha256.New, []byte(testSecret))
	mac.Write([]byte(unsigned))
	return unsigned + "." + base64.RawURLEncoding.EncodeToString(mac.Sum(nil))
}

func tokenFor(session, tab string) string {
	return makeToken(map[string]any{
		"sub": "user-1", "company_id": "company-1", "employee_id": "employee-1",
		"session_id": session, "tab_id": tab, "aud": "ai-stream",
		"iat": time.Now().Unix(), "exp": time.Now().Add(90 * time.Second).Unix(),
	})
}

func testConfig() config.Config {
	return config.Config{
		Port: "4100", AllowedOrigins: []string{"http://localhost:3000"},
		RailsInternalURL: "http://rails", StreamJWTSecret: testSecret,
		InternalServiceSecret: "internal", SetupCacheTTL: time.Minute,
		MaxBodyBytes: 65536, MaxMessages: 24, MaxMessageChars: 4000,
		MaxTotalChars: 24000, HeartbeatInterval: time.Hour,
	}
}

type fakeSetup struct {
	setup providers.SessionSetup
	err   error
}

func (f fakeSetup) Setup(context.Context, string) (providers.SessionSetup, error) {
	return f.setup, f.err
}

type fakeAdapter struct {
	mu       sync.Mutex
	calls    int
	started  chan struct{}
	canceled chan struct{}
	block    bool
	release  chan struct{}
}

func (f *fakeAdapter) Stream(ctx context.Context, setup providers.SessionSetup, messages []providers.Message, out chan<- providers.Chunk) error {
	f.mu.Lock()
	f.calls++
	call := f.calls
	f.mu.Unlock()

	if f.block && call == 1 {
		close(f.started)
		<-ctx.Done()
		close(f.canceled)
		return nil
	}
	out <- providers.Chunk{Text: "hello", Done: false}
	out <- providers.Chunk{Sources: []string{"Catalog → Products"}, Done: false}
	out <- providers.Chunk{Done: true}
	return nil
}

func setupProvider() providers.SessionSetup {
	return providers.SessionSetup{
		SessionID: "session-1", Provider: "gemini", Model: "gemini-4-hydrogen",
		APIKey: "key", BaseURL: "http://gemini", RAGStoreID: "fileSearchStores/test",
		SystemPrompt: "system", MaxOutputTokens: 100, Temperature: 0.2, CorpusVersion: 1,
	}
}

func newTestServer(t *testing.T, setup SetupProvider, adapter providers.Adapter) *httptest.Server {
	t.Helper()
	server := New(testConfig(), setup, func(string) (providers.Adapter, error) { return adapter, nil })
	return httptest.NewServer(server.Routes())
}

func postStream(t *testing.T, url, token, body string) *http.Response {
	t.Helper()
	request, err := http.NewRequest(http.MethodPost, url, strings.NewReader(body))
	if err != nil {
		t.Fatal(err)
	}
	request.Header.Set("Authorization", "Bearer "+token)
	request.Header.Set("Content-Type", "application/json")
	response, err := http.DefaultClient.Do(request)
	if err != nil {
		t.Fatal(err)
	}
	return response
}

func readEvents(t *testing.T, response *http.Response) []map[string]any {
	t.Helper()
	defer response.Body.Close()
	var events []map[string]any
	scanner := bufio.NewScanner(response.Body)
	for scanner.Scan() {
		line := scanner.Text()
		if !strings.HasPrefix(line, "data: ") {
			continue
		}
		var event map[string]any
		if err := json.Unmarshal([]byte(strings.TrimPrefix(line, "data: ")), &event); err != nil {
			t.Fatalf("decode event %q: %v", line, err)
		}
		events = append(events, event)
	}
	return events
}

func TestHealthz(t *testing.T) {
	server := httptest.NewServer(New(testConfig(), fakeSetup{}, nil).Routes())
	defer server.Close()

	response, err := http.Get(server.URL + "/healthz")
	if err != nil {
		t.Fatal(err)
	}
	defer response.Body.Close()
	if response.StatusCode != http.StatusOK {
		t.Fatalf("status = %d", response.StatusCode)
	}
	body, _ := ioReadAll(response)
	if strings.TrimSpace(body) != `{"status":"ok"}` {
		t.Fatalf("body = %q", body)
	}
}

func TestCorsPreflight(t *testing.T) {
	server := httptest.NewServer(New(testConfig(), fakeSetup{}, nil).Routes())
	defer server.Close()

	request, _ := http.NewRequest(http.MethodOptions, server.URL+"/api/v1/chat/stream", nil)
	request.Header.Set("Origin", "http://localhost:3000")
	request.Header.Set("Access-Control-Request-Method", "POST")
	request.Header.Set("Access-Control-Request-Headers", "authorization,content-type")
	response, err := http.DefaultClient.Do(request)
	if err != nil {
		t.Fatal(err)
	}
	defer response.Body.Close()

	if response.StatusCode != http.StatusNoContent {
		t.Fatalf("status = %d", response.StatusCode)
	}
	if got := response.Header.Get("Access-Control-Allow-Origin"); got != "http://localhost:3000" {
		t.Fatalf("allow origin = %q", got)
	}
	if got := response.Header.Get("Access-Control-Allow-Headers"); !strings.Contains(got, "Authorization") {
		t.Fatalf("allow headers = %q", got)
	}
}

func TestMissingToken(t *testing.T) {
	server := newTestServer(t, fakeSetup{setup: setupProvider()}, &fakeAdapter{})
	defer server.Close()

	request, _ := http.NewRequest(http.MethodPost, server.URL+"/api/v1/chat/stream", strings.NewReader(`{}`))
	response, err := http.DefaultClient.Do(request)
	if err != nil {
		t.Fatal(err)
	}
	defer response.Body.Close()
	if response.StatusCode != http.StatusUnauthorized {
		t.Fatalf("status = %d", response.StatusCode)
	}
}

func TestWrongSecretToken(t *testing.T) {
	server := newTestServer(t, fakeSetup{setup: setupProvider()}, &fakeAdapter{})
	defer server.Close()

	raw := makeTokenWithSecret(t, map[string]any{
		"sub": "user-1", "company_id": "company-1", "session_id": "session-1",
		"tab_id": "tab-1", "aud": "ai-stream", "exp": time.Now().Add(time.Minute).Unix(),
	}, "other-secret")
	response := postStream(t, server.URL+"/api/v1/chat/stream", raw, `{"session_id":"session-1","tab_id":"tab-1","messages":[{"role":"user","text":"hi"}]}`)
	defer response.Body.Close()
	if response.StatusCode != http.StatusUnauthorized {
		t.Fatalf("status = %d", response.StatusCode)
	}
}

func makeTokenWithSecret(t *testing.T, claims map[string]any, secret string) string {
	t.Helper()
	header, _ := json.Marshal(map[string]string{"alg": "HS256", "typ": "JWT"})
	payload, _ := json.Marshal(claims)
	enc := func(b []byte) string { return base64.RawURLEncoding.EncodeToString(b) }
	unsigned := enc(header) + "." + enc(payload)
	mac := hmac.New(sha256.New, []byte(secret))
	mac.Write([]byte(unsigned))
	return unsigned + "." + base64.RawURLEncoding.EncodeToString(mac.Sum(nil))
}

func TestSessionAndTabMustMatchToken(t *testing.T) {
	server := newTestServer(t, fakeSetup{setup: setupProvider()}, &fakeAdapter{})
	defer server.Close()

	response := postStream(t, server.URL+"/api/v1/chat/stream", tokenFor("session-1", "tab-1"),
		`{"session_id":"session-2","tab_id":"tab-1","messages":[{"role":"user","text":"hi"}]}`)
	defer response.Body.Close()
	if response.StatusCode != http.StatusUnauthorized {
		t.Fatalf("status = %d", response.StatusCode)
	}
}

func TestBodyLimit(t *testing.T) {
	server := newTestServer(t, fakeSetup{setup: setupProvider()}, &fakeAdapter{})
	defer server.Close()

	body := `{"messages":[{"role":"user","text":"` + strings.Repeat("x", 65536) + `"}]}`
	response := postStream(t, server.URL+"/api/v1/chat/stream", tokenFor("session-1", "tab-1"), body)
	defer response.Body.Close()
	if response.StatusCode != http.StatusRequestEntityTooLarge {
		t.Fatalf("status = %d", response.StatusCode)
	}
}

func TestSuccessfulStream(t *testing.T) {
	server := newTestServer(t, fakeSetup{setup: setupProvider()}, &fakeAdapter{})
	defer server.Close()

	response := postStream(t, server.URL+"/api/v1/chat/stream", tokenFor("session-1", "tab-1"),
		`{"session_id":"session-1","tab_id":"tab-1","messages":[{"role":"user","text":"hi"}]}`)
	if response.StatusCode != http.StatusOK {
		t.Fatalf("status = %d", response.StatusCode)
	}
	events := readEvents(t, response)
	if len(events) != 3 {
		t.Fatalf("events = %+v", events)
	}
	if events[0]["text"] != "hello" || events[0]["done"] != false {
		t.Fatalf("first event = %+v", events[0])
	}
	if events[2]["done"] != true {
		t.Fatalf("last event = %+v", events[2])
	}
}

func TestNewStreamCancelsPreviousStreamForSameUser(t *testing.T) {
	adapter := &fakeAdapter{
		block: true, started: make(chan struct{}), canceled: make(chan struct{}),
	}
	server := newTestServer(t, fakeSetup{setup: setupProvider()}, adapter)
	defer server.Close()

	firstDone := make(chan struct{})
	go func() {
		defer close(firstDone)
		response := postStream(t, server.URL+"/api/v1/chat/stream", tokenFor("session-1", "tab-1"),
			`{"session_id":"session-1","tab_id":"tab-1","messages":[{"role":"user","text":"first"}]}`)
		response.Body.Close()
	}()
	select {
	case <-adapter.started:
	case <-time.After(2 * time.Second):
		t.Fatal("first stream did not start")
	}

	response := postStream(t, server.URL+"/api/v1/chat/stream", tokenFor("session-1", "tab-1"),
		`{"session_id":"session-1","tab_id":"tab-1","messages":[{"role":"user","text":"second"}]}`)
	events := readEvents(t, response)
	if len(events) == 0 {
		t.Fatal("second stream had no events")
	}
	select {
	case <-adapter.canceled:
	case <-time.After(2 * time.Second):
		t.Fatal("first stream was not canceled")
	}
	select {
	case <-firstDone:
	case <-time.After(2 * time.Second):
		t.Fatal("first request did not finish")
	}
}

func ioReadAll(response *http.Response) (string, error) {
	var buffer bytes.Buffer
	_, err := buffer.ReadFrom(response.Body)
	return buffer.String(), err
}
