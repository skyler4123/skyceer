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

func TestSelectorSendsWholeConversationAndCatalog(t *testing.T) {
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

	selection := selector.Select(context.Background(), messages, selectorCatalog(t))
	ids := selection.IDs

	if len(ids) != 2 || ids[0] != "a-page" || ids[1] != "faq-start" {
		t.Fatalf("ids = %v", ids)
	}
	if selection.FollowUp {
		t.Fatal("follow_up parsed true from a response without the flag")
	}
	if !strings.Contains(prompt, "user: old question that should not travel") {
		t.Fatal("selector dropped the earliest user question from the transcript")
	}
	if !strings.Contains(prompt, "user: How do I start?") {
		t.Fatalf("prompt is missing the latest turn:\n%s", prompt)
	}
	if !strings.Contains(prompt, "earliest user question") {
		t.Fatal("prompt is missing the pronoun-resolution rule")
	}
	if !strings.Contains(prompt, "only when the user asks for support") {
		t.Fatal("prompt is missing the Help Center routing rule")
	}
	if !strings.Contains(prompt, `Set "follow_up" to true`) {
		t.Fatal("prompt is missing the follow_up flag instruction")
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
	selector.Select(context.Background(), []Message{{Role: "user", Content: strings.Repeat("x", 1100)}}, selectorCatalog(t))

	if strings.Contains(prompt, strings.Repeat("x", 1001)) {
		t.Fatal("a long message was not truncated at 1,000 chars")
	}
	if !strings.Contains(prompt, strings.Repeat("x", 900)) {
		t.Fatal("a long message was truncated below 1,000 chars")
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
	ids := selector.Select(context.Background(), []Message{{Role: "user", Content: "hi"}}, selectorCatalog(t)).IDs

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
	if selection := selector.Select(context.Background(), []Message{{Role: "user", Content: "hi"}}, selectorCatalog(t)); len(selection.IDs) != 0 || selection.FollowUp {
		t.Fatalf("selection = %+v, want empty", selection)
	}
}

func TestSelectorReturnsEmptyOnHTTPError(t *testing.T) {
	server := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		w.WriteHeader(http.StatusInternalServerError)
	}))
	defer server.Close()

	selector := &Selector{Client: server.Client(), Model: "gemini-test", BaseURL: server.URL}
	if selection := selector.Select(context.Background(), []Message{{Role: "user", Content: "hi"}}, selectorCatalog(t)); len(selection.IDs) != 0 || selection.FollowUp {
		t.Fatalf("selection = %+v, want empty", selection)
	}
}

func TestSelectorAcceptsAlternateKeys(t *testing.T) {
	server := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		_, _ = w.Write([]byte(geminiTextResponse("```json\n{\"pages\":[\"z-page\"]}\n```")))
	}))
	defer server.Close()

	selector := &Selector{Client: server.Client(), Model: "gemini-test", BaseURL: server.URL}
	ids := selector.Select(context.Background(), []Message{{Role: "user", Content: "hi"}}, selectorCatalog(t)).IDs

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
	ids := selector.Select(context.Background(), []Message{{Role: "user", Content: "hi"}}, selectorCatalog(t)).IDs

	if len(ids) != 1 || ids[0] != "a-page" {
		t.Fatalf("ids = %v", ids)
	}
}

func TestSelectorParsesFollowUpFlag(t *testing.T) {
	cases := []struct {
		name     string
		response string
		want     bool
	}{
		{"true", `{"ids":["a-page"],"follow_up":true}`, true},
		{"false", `{"ids":["a-page"],"follow_up":false}`, false},
		{"absent", `{"ids":["a-page"]}`, false},
		{"non-boolean", `{"ids":["a-page"],"follow_up":"yes"}`, false},
		{"alternate key with flag", `{"pages":["a-page"],"follow_up":true}`, true},
	}
	for _, tc := range cases {
		t.Run(tc.name, func(t *testing.T) {
			server := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
				w.Header().Set("Content-Type", "application/json")
				_, _ = w.Write([]byte(geminiTextResponse(tc.response)))
			}))
			defer server.Close()

			selector := &Selector{Client: server.Client(), Model: "gemini-test", BaseURL: server.URL}
			selection := selector.Select(context.Background(), []Message{{Role: "user", Content: "hi"}}, selectorCatalog(t))

			if selection.FollowUp != tc.want {
				t.Fatalf("follow_up = %v, want %v", selection.FollowUp, tc.want)
			}
			if len(selection.IDs) != 1 || selection.IDs[0] != "a-page" {
				t.Fatalf("ids = %v, want [a-page]", selection.IDs)
			}
		})
	}
}
