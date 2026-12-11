package main

import (
	"context"
	"encoding/json"
	"io"
	"net/http"
	"net/http/httptest"
	"strings"
	"testing"
	"time"
)

func selectorCatalog(t *testing.T) *Catalog {
	t.Helper()
	return BuildCatalog(catalogCorpus(t))
}

func geminiTextResponse(text string) string {
	payload := map[string]any{
		"candidates": []any{
			map[string]any{
				"content": map[string]any{
					"parts": []any{map[string]any{"text": text}},
				},
			},
		},
	}
	encoded, _ := json.Marshal(payload)
	return string(encoded)
}

func TestSelectorSendsRecentTurnsAndCatalog(t *testing.T) {
	var prompt string
	server := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		if r.Method != http.MethodPost {
			t.Errorf("method = %s", r.Method)
		}
		if r.URL.Path != "/models/gemini-test:generateContent" {
			t.Errorf("path = %s", r.URL.Path)
		}
		if r.Header.Get("x-goog-api-key") != "test-key" {
			t.Errorf("key header = %q", r.Header.Get("x-goog-api-key"))
		}

		var body geminiRequest
		if err := json.NewDecoder(r.Body).Decode(&body); err != nil {
			t.Errorf("decode: %v", err)
		}
		prompt = body.Contents[0].Parts[0].Text

		w.Header().Set("Content-Type", "application/json")
		_, _ = w.Write([]byte(geminiTextResponse(`{"ids":["a-page","faq-start"]}`)))
	}))
	defer server.Close()

	selector := &Selector{
		Client:  server.Client(),
		Model:   "gemini-test",
		APIKey:  "test-key",
		BaseURL: server.URL,
		Timeout: 4 * time.Second,
	}

	messages := []Message{
		{Role: "user", Content: "old question that should not travel"},
		{Role: "assistant", Content: "old answer"},
		{Role: "user", Content: "another question"},
		{Role: "assistant", Content: "another answer"},
		{Role: "user", Content: "How do I start?"},
	}

	ids := selector.Select(context.Background(), messages, selectorCatalog(t))

	if len(ids) != 2 || ids[0] != "a-page" || ids[1] != "faq-start" {
		t.Fatalf("ids = %v", ids)
	}
	if strings.Contains(prompt, "old question") {
		t.Fatal("selector sent more than the last four turns")
	}
	if !strings.Contains(prompt, "user: How do I start?") {
		t.Fatalf("prompt is missing the latest turn:\n%s", prompt)
	}
	if !strings.Contains(prompt, "[page] a-page | Alpha Page") {
		t.Fatal("prompt is missing the catalog")
	}
	if !strings.Contains(prompt, "Vietnamese") {
		t.Fatal("prompt is missing the label/Vietnamese rule")
	}
	if !strings.Contains(prompt, "span several screens") {
		t.Fatal("prompt is missing the multi-screen how-to rule")
	}
}

func TestSelectorTruncatesLongMessages(t *testing.T) {
	var prompt string
	server := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		var body geminiRequest
		_ = json.NewDecoder(r.Body).Decode(&body)
		prompt = body.Contents[0].Parts[0].Text
		_, _ = w.Write([]byte(geminiTextResponse(`{"ids":[]}`)))
	}))
	defer server.Close()

	selector := &Selector{Client: server.Client(), Model: "gemini-test", BaseURL: server.URL}
	selector.Select(context.Background(), []Message{{Role: "user", Content: strings.Repeat("x", 600)}}, selectorCatalog(t))

	if strings.Contains(prompt, strings.Repeat("x", 501)) {
		t.Fatal("a long message was not truncated")
	}
	if !strings.Contains(prompt, "...") {
		t.Fatal("truncated message has no omission marker")
	}
}

func TestSelectorDropsUnknownAndDuplicates(t *testing.T) {
	server := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		_, _ = w.Write([]byte(geminiTextResponse(`{"ids":["a-page","z-page","faq-start","ui-labels","nope","a-page","another"]}`)))
	}))
	defer server.Close()

	selector := &Selector{Client: server.Client(), Model: "gemini-test", BaseURL: server.URL}
	ids := selector.Select(context.Background(), []Message{{Role: "user", Content: "hi"}}, selectorCatalog(t))

	if len(ids) != 4 {
		t.Fatalf("ids = %v, want the four known ids", ids)
	}
}

func TestSelectorReturnsEmptyOnInvalidJSON(t *testing.T) {
	server := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		_, _ = w.Write([]byte(geminiTextResponse("not json at all")))
	}))
	defer server.Close()

	selector := &Selector{Client: server.Client(), Model: "gemini-test", BaseURL: server.URL}
	if ids := selector.Select(context.Background(), []Message{{Role: "user", Content: "hi"}}, selectorCatalog(t)); len(ids) != 0 {
		t.Fatalf("ids = %v, want empty", ids)
	}
}

func TestSelectorReturnsEmptyOnHTTPError(t *testing.T) {
	server := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		w.WriteHeader(http.StatusInternalServerError)
	}))
	defer server.Close()

	selector := &Selector{Client: server.Client(), Model: "gemini-test", BaseURL: server.URL}
	if ids := selector.Select(context.Background(), []Message{{Role: "user", Content: "hi"}}, selectorCatalog(t)); len(ids) != 0 {
		t.Fatalf("ids = %v, want empty", ids)
	}
}

func TestSelectorAcceptsAlternateKeys(t *testing.T) {
	server := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		_, _ = w.Write([]byte(geminiTextResponse("```json\n{\"pages\":[\"z-page\"]}\n```")))
	}))
	defer server.Close()

	selector := &Selector{Client: server.Client(), Model: "gemini-test", BaseURL: server.URL}
	ids := selector.Select(context.Background(), []Message{{Role: "user", Content: "hi"}}, selectorCatalog(t))

	if len(ids) != 1 || ids[0] != "z-page" {
		t.Fatalf("ids = %v", ids)
	}
}

func TestSelectorReadsTheWholeTextBody(t *testing.T) {
	server := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		_, _ = io.WriteString(w, geminiTextResponse(`{"ids":["a-page"]}`))
	}))
	defer server.Close()

	selector := &Selector{Client: server.Client(), Model: "gemini-test", BaseURL: server.URL}
	ids := selector.Select(context.Background(), []Message{{Role: "user", Content: "hi"}}, selectorCatalog(t))

	if len(ids) != 1 || ids[0] != "a-page" {
		t.Fatalf("ids = %v", ids)
	}
}
