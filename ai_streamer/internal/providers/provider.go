package providers

import "context"

// SessionSetup is the payload returned by Rails' internal setup endpoint.
type SessionSetup struct {
	SessionID       string  `json:"session_id"`
	Provider        string  `json:"provider"`
	Model           string  `json:"model"`
	APIKey          string  `json:"api_key"`
	BaseURL         string  `json:"base_url"`
	RAGStoreID      string  `json:"rag_store_id"`
	SystemPrompt    string  `json:"system_prompt"`
	MaxOutputTokens int     `json:"max_output_tokens"`
	Temperature     float64 `json:"temperature"`
	CorpusVersion   int     `json:"corpus_version"`
}

// Message is one chat turn as received from Deep Chat.
type Message struct {
	Role string `json:"role"`
	Text string `json:"text"`
}

// Usage is the provider token usage attached to the final chunk.
type Usage struct {
	InputTokens  int `json:"input_tokens,omitempty"`
	OutputTokens int `json:"output_tokens,omitempty"`
}

// Chunk is the canonical stream event emitted to the browser.
type Chunk struct {
	Text    string   `json:"text,omitempty"`
	Sources []string `json:"sources,omitempty"`
	Done    bool     `json:"done"`
	Error   string   `json:"error,omitempty"`
	Usage   *Usage   `json:"usage,omitempty"`
}

// Adapter maps one provider to the canonical chunk stream.
type Adapter interface {
	Stream(ctx context.Context, setup SessionSetup, messages []Message, out chan<- Chunk) error
}
