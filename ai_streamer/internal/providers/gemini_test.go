package providers

import (
	"context"
	"encoding/json"
	"fmt"
	"net/http"
	"net/http/httptest"
	"strings"
	"testing"
)

func collectChunks(t *testing.T, adapter Adapter, setup SessionSetup, messages []Message) []Chunk {
	t.Helper()
	out := make(chan Chunk, 16)
	errCh := make(chan error, 1)
	go func() {
		errCh <- adapter.Stream(context.Background(), setup, messages, out)
		close(out)
	}()

	var chunks []Chunk
	for chunk := range out {
		chunks = append(chunks, chunk)
	}
	if err := <-errCh; err != nil {
		t.Fatalf("Stream: %v", err)
	}
	return chunks
}

func TestGeminiStreamMapsMessagesToolsTextSourcesAndUsage(t *testing.T) {
	server := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		if r.URL.Path != "/v1beta/models/gemini-4-hydrogen:streamGenerateContent" {
			t.Errorf("path = %q", r.URL.Path)
		}
		if r.URL.Query().Get("alt") != "sse" {
			t.Errorf("alt = %q", r.URL.Query().Get("alt"))
		}
		if got := r.Header.Get("x-goog-api-key"); got != "gemini-key" {
			t.Errorf("api key header = %q", got)
		}
		var body map[string]any
		if err := json.NewDecoder(r.Body).Decode(&body); err != nil {
			t.Errorf("decode request: %v", err)
		}
		contents, _ := body["contents"].([]any)
		if len(contents) != 3 {
			t.Errorf("contents = %#v", contents)
		}
		if role := contents[1].(map[string]any)["role"]; role != "model" {
			t.Errorf("assistant role = %v", role)
		}
		tools, _ := body["tools"].([]any)
		fileSearch, _ := tools[0].(map[string]any)["fileSearch"].(map[string]any)
		stores, _ := fileSearch["fileSearchStoreNames"].([]any)
		if len(stores) != 1 || stores[0] != "fileSearchStores/test-store" {
			t.Errorf("stores = %#v", stores)
		}
		system := body["systemInstruction"].(map[string]any)["parts"].([]any)[0].(map[string]any)["text"]
		if system != "system prompt" {
			t.Errorf("system = %v", system)
		}
		generation, _ := body["generationConfig"].(map[string]any)
		if generation["temperature"] != 0.2 || generation["maxOutputTokens"] != float64(100) {
			t.Errorf("generation = %#v", generation)
		}

		w.Header().Set("Content-Type", "text/event-stream")
		fmt.Fprint(w, "data: {\"candidates\":[{\"content\":{\"parts\":[{\"text\":\"Hello \"}]}}]}\n\n")
		fmt.Fprint(w, "data: {\"candidates\":[{\"content\":{\"parts\":[{\"text\":\"world\"}]},\"groundingMetadata\":{\"groundingChunks\":[{\"retrievedContext\":{\"title\":\"Catalog → Products\"}},{\"retrievedContext\":{\"title\":\"Catalog → Products\"}}]}}],\"usageMetadata\":{\"promptTokenCount\":3,\"candidatesTokenCount\":2}}\n\n")
	}))
	defer server.Close()

	adapter := NewGeminiAdapter()
	chunks := collectChunks(t, adapter, SessionSetup{
		BaseURL: server.URL + "/v1beta", Model: "gemini-4-hydrogen", APIKey: "gemini-key",
		RAGStoreID: "fileSearchStores/test-store", SystemPrompt: "system prompt",
		MaxOutputTokens: 100, Temperature: 0.2,
	}, []Message{
		{Role: "user", Text: "Hi"},
		{Role: "assistant", Text: "Hello"},
		{Role: "user", Text: "Again"},
	})

	if len(chunks) != 4 {
		t.Fatalf("chunks = %#v", chunks)
	}
	if chunks[0].Text != "Hello " || chunks[0].Done {
		t.Fatalf("first chunk = %#v", chunks[0])
	}
	if chunks[1].Text != "world" || chunks[1].Done {
		t.Fatalf("second chunk = %#v", chunks[1])
	}
	if len(chunks[2].Sources) != 1 || chunks[2].Sources[0] != "Catalog → Products" {
		t.Fatalf("sources = %#v", chunks[2].Sources)
	}
	if !chunks[3].Done || chunks[3].Usage == nil || chunks[3].Usage.InputTokens != 3 || chunks[3].Usage.OutputTokens != 2 {
		t.Fatalf("done chunk = %#v", chunks[3])
	}
}

func TestGeminiStreamSkipsThoughtParts(t *testing.T) {
	server := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		w.Header().Set("Content-Type", "text/event-stream")
		fmt.Fprint(w, "data: {\"candidates\":[{\"content\":{\"parts\":[{\"text\":\"thinking\",\"thought\":true},{\"text\":\"answer\"}]}}]}\n\n")
	}))
	defer server.Close()

	chunks := collectChunks(t, NewGeminiAdapter(), SessionSetup{
		BaseURL: server.URL + "/v1beta", Model: "gemini-4-hydrogen", APIKey: "key",
		RAGStoreID: "fileSearchStores/store", SystemPrompt: "system",
	}, []Message{{Role: "user", Text: "Hi"}})

	if len(chunks) != 2 || chunks[0].Text != "answer" || !chunks[1].Done {
		t.Fatalf("chunks = %#v", chunks)
	}
}

func TestGeminiStreamMapsRateLimitToErrorChunk(t *testing.T) {
	server := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		w.WriteHeader(http.StatusTooManyRequests)
		_, _ = w.Write([]byte(`{"error":{"message":"quota"}}`))
	}))
	defer server.Close()

	chunks := collectChunks(t, NewGeminiAdapter(), SessionSetup{
		BaseURL: server.URL + "/v1beta", Model: "gemini-4-hydrogen", APIKey: "secret-key",
		RAGStoreID: "fileSearchStores/store", SystemPrompt: "system",
	}, []Message{{Role: "user", Text: "Hi"}})

	if len(chunks) != 1 || !chunks[0].Done || chunks[0].Error == "" {
		t.Fatalf("chunks = %#v", chunks)
	}
	if strings.Contains(chunks[0].Error, "secret-key") {
		t.Fatalf("error leaked key: %q", chunks[0].Error)
	}
}

func TestGeminiStreamMapsBlockedPromptToErrorChunk(t *testing.T) {
	server := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		w.Header().Set("Content-Type", "text/event-stream")
		fmt.Fprint(w, "data: {\"promptFeedback\":{\"blockReason\":\"SAFETY\"}}\n\n")
	}))
	defer server.Close()

	chunks := collectChunks(t, NewGeminiAdapter(), SessionSetup{
		BaseURL: server.URL + "/v1beta", Model: "gemini-4-hydrogen", APIKey: "key",
		RAGStoreID: "fileSearchStores/store", SystemPrompt: "system",
	}, []Message{{Role: "user", Text: "Hi"}})

	if len(chunks) != 1 || !chunks[0].Done || chunks[0].Error == "" {
		t.Fatalf("chunks = %#v", chunks)
	}
}
