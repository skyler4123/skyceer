package providers

import (
	"bufio"
	"bytes"
	"context"
	"encoding/json"
	"fmt"
	"io"
	"net/http"
	"strings"
)

// GeminiAdapter maps generateContent streaming responses to the canonical chunk
// format. It uses the provider-managed File Search tool, so no corpus is sent
// from the browser.
type GeminiAdapter struct {
	HTTP *http.Client
}

// NewGeminiAdapter builds the adapter with a streaming-friendly client.
func NewGeminiAdapter() *GeminiAdapter {
	return &GeminiAdapter{HTTP: &http.Client{Timeout: 0}}
}

type geminiEvent struct {
	Candidates []struct {
		Content struct {
			Parts []struct {
				Text    string `json:"text"`
				Thought bool   `json:"thought"`
			} `json:"parts"`
		} `json:"content"`
		FinishReason      string `json:"finishReason"`
		GroundingMetadata struct {
			GroundingChunks []struct {
				RetrievedContext struct {
					Title string `json:"title"`
				} `json:"retrievedContext"`
			} `json:"groundingChunks"`
		} `json:"groundingMetadata"`
	} `json:"candidates"`
	PromptFeedback struct {
		BlockReason string `json:"blockReason"`
	} `json:"promptFeedback"`
	UsageMetadata struct {
		PromptTokenCount     int `json:"promptTokenCount"`
		CandidatesTokenCount int `json:"candidatesTokenCount"`
	} `json:"usageMetadata"`
}

// Stream sends the request and emits text, unique sources, then one done chunk.
func (a *GeminiAdapter) Stream(ctx context.Context, setup SessionSetup, messages []Message, out chan<- Chunk) error {
	body := geminiRequestBody(setup, messages)
	payload, err := json.Marshal(body)
	if err != nil {
		out <- errorChunk("The assistant is unavailable right now.")
		return nil
	}

	model := strings.TrimPrefix(setup.Model, "models/")
	endpoint := fmt.Sprintf(
		"%s/models/%s:streamGenerateContent?alt=sse",
		strings.TrimRight(setup.BaseURL, "/"), model,
	)
	request, err := http.NewRequestWithContext(ctx, http.MethodPost, endpoint, bytes.NewReader(payload))
	if err != nil {
		out <- errorChunk("The assistant is unavailable right now.")
		return nil
	}
	request.Header.Set("Content-Type", "application/json")
	request.Header.Set("Accept", "text/event-stream")
	request.Header.Set("x-goog-api-key", setup.APIKey)

	client := a.HTTP
	if client == nil {
		client = &http.Client{Timeout: 0}
	}
	response, err := client.Do(request)
	if err != nil {
		out <- errorChunk("The assistant is unavailable right now.")
		return nil
	}
	defer response.Body.Close()

	if response.StatusCode != http.StatusOK {
		_, _ = io.Copy(io.Discard, io.LimitReader(response.Body, 1<<20))
		out <- errorChunk(statusMessage(response.StatusCode))
		return nil
	}

	sources := []string{}
	seenSources := map[string]bool{}
	var usage *Usage
	blocked := ""
	scanner := bufio.NewScanner(response.Body)
	scanner.Buffer(make([]byte, 64*1024), 1<<20)

	for scanner.Scan() {
		line := strings.TrimSpace(scanner.Text())
		if line == "" || strings.HasPrefix(line, ":") {
			continue
		}
		if !strings.HasPrefix(line, "data:") {
			continue
		}
		data := strings.TrimSpace(strings.TrimPrefix(line, "data:"))
		if data == "" || data == "[DONE]" {
			continue
		}

		var event geminiEvent
		if err := json.Unmarshal([]byte(data), &event); err != nil {
			continue
		}
		if event.PromptFeedback.BlockReason != "" {
			blocked = event.PromptFeedback.BlockReason
			break
		}
		if event.UsageMetadata.PromptTokenCount != 0 || event.UsageMetadata.CandidatesTokenCount != 0 {
			usage = &Usage{
				InputTokens: event.UsageMetadata.PromptTokenCount,
				OutputTokens: event.UsageMetadata.CandidatesTokenCount,
			}
		}

		for _, candidate := range event.Candidates {
			if candidate.FinishReason == "SAFETY" || candidate.FinishReason == "BLOCKED" {
				blocked = candidate.FinishReason
			}
			for _, part := range candidate.Content.Parts {
				if part.Thought || part.Text == "" {
					continue
				}
				out <- Chunk{Text: part.Text}
			}
			for _, chunk := range candidate.GroundingMetadata.GroundingChunks {
				title := strings.TrimSpace(chunk.RetrievedContext.Title)
				if title == "" || seenSources[title] {
					continue
				}
				seenSources[title] = true
				sources = append(sources, title)
			}
		}
		if blocked != "" {
			break
		}
	}

	if blocked != "" {
		out <- errorChunk("That message could not be answered. Try rephrasing it.")
		return nil
	}
	if err := scanner.Err(); err != nil {
		if ctx.Err() != nil {
			return nil
		}
		out <- errorChunk("The assistant is unavailable right now.")
		return nil
	}

	if len(sources) > 0 {
		out <- Chunk{Sources: sources}
	}
	out <- Chunk{Done: true, Usage: usage}
	return nil
}

func geminiRequestBody(setup SessionSetup, messages []Message) map[string]any {
	contents := make([]map[string]any, 0, len(messages))
	for _, message := range messages {
		role := "user"
		if message.Role == "ai" || message.Role == "assistant" || message.Role == "model" {
			role = "model"
		}
		contents = append(contents, map[string]any{
			"role":  role,
			"parts": []map[string]any{{"text": message.Text}},
		})
	}

	body := map[string]any{
		"contents": contents,
		"generationConfig": map[string]any{
			"temperature":     setup.Temperature,
			"maxOutputTokens": setup.MaxOutputTokens,
		},
	}
	if setup.SystemPrompt != "" {
		body["systemInstruction"] = map[string]any{
			"parts": []map[string]any{{"text": setup.SystemPrompt}},
		}
	}
	if setup.RAGStoreID != "" {
		body["tools"] = []map[string]any{
			{
				"fileSearch": map[string]any{
					"fileSearchStoreNames": []string{setup.RAGStoreID},
				},
			},
		}
	}
	return body
}

func errorChunk(message string) Chunk {
	return Chunk{Error: message, Done: true}
}

func statusMessage(status int) string {
	switch {
	case status == http.StatusTooManyRequests:
		return "The assistant is busy right now. Please try again in a moment."
	case status == http.StatusUnauthorized || status == http.StatusForbidden:
		return "The assistant could not be authenticated. Please try again."
	default:
		return "The assistant is unavailable right now."
	}
}
