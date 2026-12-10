package main

import (
	"context"
	"encoding/json"
	"net/http"
	"net/http/httptest"
	"strings"
	"testing"
)

func statusRequest(application *app, method, path string, secret string) *httptest.ResponseRecorder {
	recorder := httptest.NewRecorder()
	request := httptest.NewRequest(method, path, nil)
	if secret != "" {
		request.Header.Set("X-Internal-Auth", secret)
	}

	if strings.HasSuffix(path, "/check") {
		application.handleCheck(recorder, request)
	} else {
		application.handleStatus(recorder, request)
	}

	return recorder
}

func TestStatusRequiresInternalSecret(t *testing.T) {
	application := newApp(testConfig())

	for _, secret := range []string{"", "wrong"} {
		recorder := statusRequest(application, http.MethodGet, "/internal/ai/status", secret)
		if recorder.Code != http.StatusUnauthorized {
			t.Fatalf("secret %q: status = %d", secret, recorder.Code)
		}
	}
}

func TestStatusOmitsAPIKeyAndReportsCorpus(t *testing.T) {
	rails := httptest.NewServer(runtimeRails("http://gemini.test", "key-1"))
	defer rails.Close()

	config := testConfigWithRails(rails.URL)
	config.docsDir = writeCorpus(t, testCorpusFiles())
	application := newApp(config)

	if _, err := application.configCache.Get(context.Background()); err != nil {
		t.Fatalf("prime config: %v", err)
	}

	recorder := statusRequest(application, http.MethodGet, "/internal/ai/status", "internal")
	if recorder.Code != http.StatusOK {
		t.Fatalf("status = %d, body = %s", recorder.Code, recorder.Body.String())
	}

	body := recorder.Body.String()
	if strings.Contains(body, "key-1") {
		t.Fatalf("status leaks the key: %s", body)
	}

	var status struct {
		Configured     bool   `json:"configured"`
		KeyFingerprint string `json:"key_fingerprint"`
		Corpus         struct {
			Version int `json:"version"`
			Files   int `json:"files"`
			Pages   int `json:"pages"`
			FAQ     int `json:"faq"`
		} `json:"corpus"`
	}
	if err := json.Unmarshal(recorder.Body.Bytes(), &status); err != nil {
		t.Fatalf("decode status: %v", err)
	}

	if !status.Configured || status.KeyFingerprint != fingerprint("key-1") {
		t.Fatalf("status = %+v", status)
	}
	if status.Corpus.Version != 7 || status.Corpus.Files != 3 || status.Corpus.Pages != 1 || status.Corpus.FAQ != 1 {
		t.Fatalf("corpus = %+v", status.Corpus)
	}
}

func TestCheckRefreshesConfigThenListsModels(t *testing.T) {
	gemini := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		if r.URL.Path != "/models" {
			t.Errorf("path = %s", r.URL.Path)
		}
		if r.Header.Get("x-goog-api-key") != "key-2" {
			t.Errorf("key = %q", r.Header.Get("x-goog-api-key"))
		}

		w.Header().Set("Content-Type", "application/json")
		_, _ = w.Write([]byte(`{
			"models": [
				{"name":"models/gemini-test","displayName":"Gemini Test","inputTokenLimit":1000,"outputTokenLimit":100,"supportedGenerationMethods":["generateContent"]},
				{"name":"models/embed","displayName":"Embed","inputTokenLimit":10,"outputTokenLimit":1,"supportedGenerationMethods":["embedContent"]}
			]
		}`))
	}))
	defer gemini.Close()

	runtimeHits := 0
	rails := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		switch r.URL.Path {
		case "/internal/ai/runtime_config":
			runtimeHits++
			w.Header().Set("Content-Type", "application/json")
			_, _ = w.Write([]byte(runtimeConfigJSON(gemini.URL, "key-2")))
		default:
			http.NotFound(w, r)
		}
	}))
	defer rails.Close()

	application := newApp(testConfigWithRails(rails.URL))
	recorder := statusRequest(application, http.MethodPost, "/internal/ai/check", "internal")

	if recorder.Code != http.StatusOK {
		t.Fatalf("status = %d, body = %s", recorder.Code, recorder.Body.String())
	}
	if runtimeHits != 1 {
		t.Fatalf("runtime pulls = %d, want 1", runtimeHits)
	}

	var check struct {
		Valid   bool   `json:"valid"`
		Message string `json:"message"`
		Models  []struct {
			ID               string `json:"id"`
			InputTokenLimit  int    `json:"input_token_limit"`
			OutputTokenLimit int    `json:"output_token_limit"`
		} `json:"models"`
	}
	if err := json.Unmarshal(recorder.Body.Bytes(), &check); err != nil {
		t.Fatalf("decode check: %v", err)
	}

	if !check.Valid || len(check.Models) != 1 || check.Models[0].ID != "gemini-test" {
		t.Fatalf("check = %+v", check)
	}
	if check.Models[0].InputTokenLimit != 1000 || check.Models[0].OutputTokenLimit != 100 {
		t.Fatalf("limits = %+v", check.Models[0])
	}
	if !strings.Contains(check.Message, "Connected") {
		t.Fatalf("message = %q", check.Message)
	}
	if strings.Contains(recorder.Body.String(), "key-2") {
		t.Fatal("check leaks the key")
	}
}

func TestCheckReportsProviderFailure(t *testing.T) {
	gemini := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, _ *http.Request) {
		w.WriteHeader(http.StatusUnauthorized)
	}))
	defer gemini.Close()

	rails := httptest.NewServer(runtimeRails(gemini.URL, "key-1"))
	defer rails.Close()

	application := newApp(testConfigWithRails(rails.URL))
	recorder := statusRequest(application, http.MethodPost, "/internal/ai/check", "internal")

	if recorder.Code != http.StatusOK {
		t.Fatalf("status = %d", recorder.Code)
	}

	var check struct {
		Valid   bool   `json:"valid"`
		Message string `json:"message"`
	}
	_ = json.Unmarshal(recorder.Body.Bytes(), &check)

	if check.Valid || !strings.Contains(check.Message, "rejected") {
		t.Fatalf("check = %+v", check)
	}
}

func TestCheckWithoutConfig(t *testing.T) {
	rails := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, _ *http.Request) {
		w.WriteHeader(http.StatusServiceUnavailable)
		_, _ = w.Write([]byte(`{"errors":["AI is not configured."]}`))
	}))
	defer rails.Close()

	application := newApp(testConfigWithRails(rails.URL))
	recorder := statusRequest(application, http.MethodPost, "/internal/ai/check", "internal")

	var check struct {
		Valid   bool   `json:"valid"`
		Message string `json:"message"`
	}
	_ = json.Unmarshal(recorder.Body.Bytes(), &check)

	if check.Valid || !strings.Contains(check.Message, "not configured") {
		t.Fatalf("check = %+v", check)
	}
}
