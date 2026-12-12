package main

import (
	"bytes"
	"context"
	"encoding/json"
	"errors"
	"fmt"
	"io"
	"log"
	"net/http"
	"net/url"
	"strings"
	"time"
)

const (
	selectorTimeout        = 4 * time.Second
	selectorRecentMessages = 4
	selectorMessageChars   = 500
	selectorMaxTokens      = 256
)

// Selector picks the documentation entries that answer the current
// conversation. This is a routing call, not the answer: it sends a compact
// catalog plus the last few turns to the chat model and expects JSON ids. It
// never fails the stream — an empty list makes the prompt fall back to the base
// rules and navigation map, which is a safe answer rather than an error.
type Selector struct {
	Client  *http.Client
	Model   string
	APIKey  string
	BaseURL string
	Timeout time.Duration
}

func (s *Selector) Select(ctx context.Context, messages []Message, catalog *Catalog) []string {
	conversation := selectorConversation(messages)
	if !hasUserMessage(conversation) {
		return nil
	}

	timeout := s.Timeout
	if timeout <= 0 {
		timeout = selectorTimeout
	}

	requestContext, cancel := context.WithTimeout(ctx, timeout)
	defer cancel()

	started := time.Now()
	ids, err := s.selectIDs(requestContext, conversation, catalog)
	if err != nil {
		log.Printf("[chatbot] selector failed: %v", err)
		return nil
	}

	log.Printf("[chatbot] selector ids=%s elapsed_ms=%d", strings.Join(ids, ","), time.Since(started).Milliseconds())
	return ids
}

func (s *Selector) selectIDs(ctx context.Context, conversation []Message, catalog *Catalog) ([]string, error) {
	body, err := json.Marshal(geminiRequest{
		Contents: []geminiContent{{
			Role:  "user",
			Parts: []geminiPart{{Text: selectorPrompt(conversation, catalog)}},
		}},
		GenerationConfig: map[string]any{
			"temperature":     0.0,
			"maxOutputTokens": selectorMaxTokens,
		},
	})
	if err != nil {
		return nil, errors.New("could not prepare the routing request")
	}

	endpoint := strings.TrimRight(s.BaseURL, "/") +
		"/models/" + url.PathEscape(s.Model) + ":generateContent"

	request, err := http.NewRequestWithContext(ctx, http.MethodPost, endpoint, bytes.NewReader(body))
	if err != nil {
		return nil, errors.New("could not prepare the routing request")
	}

	request.Header.Set("Content-Type", "application/json")
	request.Header.Set("Accept", "application/json")
	request.Header.Set("x-goog-api-key", s.APIKey)

	client := s.Client
	if client == nil {
		client = geminiClient
	}

	response, err := client.Do(request)
	if err != nil {
		return nil, err
	}
	defer response.Body.Close()

	if response.StatusCode != http.StatusOK {
		_, _ = io.Copy(io.Discard, io.LimitReader(response.Body, 64<<10))
		return nil, fmt.Errorf("routing call failed (HTTP %d)", response.StatusCode)
	}

	raw, err := io.ReadAll(io.LimitReader(response.Body, 1<<20))
	if err != nil {
		return nil, err
	}

	var chunk geminiChunk
	if err := json.Unmarshal(raw, &chunk); err != nil {
		return nil, err
	}

	return catalogIDs(chunkText(chunk), catalog), nil
}

func selectorPrompt(conversation []Message, catalog *Catalog) string {
	transcript := make([]string, 0, selectorRecentMessages)
	recent := conversation
	if len(recent) > selectorRecentMessages {
		recent = recent[len(recent)-selectorRecentMessages:]
	}
	for _, message := range recent {
		transcript = append(transcript, message.Role+": "+truncateRunes(message.Content, selectorMessageChars))
	}

	return fmt.Sprintf(`You route questions to Skyceer product documentation.
Choose at most %d catalog ids that answer the user's question, including every part of it.
Use the recent conversation to resolve follow-ups such as "and how?" or "what about mobile?".
For how-to, set-up, or use questions that span several screens, include the concept or task entry and every related page needed to answer the whole workflow, up to the five-id limit.
The user may write in Vietnamese; match meaning, not words.
If the user writes in Vietnamese or asks for a label/translation, include ui-labels so screen, button, and status names use the official translations.
If no product page is relevant, return an empty list.
Return strict JSON only: {"ids":["..."]}
Do not explain, do not use markdown, and never invent an id.

Catalog:
%s

Recent conversation:
%s`, maxSelected, catalog.PromptText(), strings.Join(transcript, "\n"))
}

// catalogIDs extracts the JSON object from the model text, accepts the id keys
// the model has used over time, and validates them against the catalog.
func catalogIDs(text string, catalog *Catalog) []string {
	start := strings.Index(text, "{")
	end := strings.LastIndex(text, "}")
	if start < 0 || end <= start {
		return []string{}
	}

	var payload map[string]any
	if err := json.Unmarshal([]byte(text[start:end+1]), &payload); err != nil {
		return []string{}
	}

	var raw []any
	for _, key := range []string{"ids", "pages", "entries"} {
		value, ok := payload[key]
		if !ok {
			continue
		}
		list, ok := value.([]any)
		if !ok {
			continue
		}
		raw = list
		break
	}

	if raw == nil {
		return []string{}
	}

	ids := make([]string, 0, len(raw))
	for _, value := range raw {
		ids = append(ids, fmt.Sprint(value))
	}

	entries := catalog.Fetch(ids)
	result := make([]string, 0, len(entries))
	for _, entry := range entries {
		result = append(result, entry.ID)
	}

	return result
}

func selectorConversation(messages []Message) []Message {
	conversation := make([]Message, 0, len(messages))

	for _, message := range messages {
		role := strings.TrimSpace(message.Role)
		content := strings.TrimSpace(message.Content)
		if (role != "user" && role != "assistant") || content == "" {
			continue
		}

		conversation = append(conversation, Message{Role: role, Content: content})
	}

	return conversation
}

func hasUserMessage(messages []Message) bool {
	for _, message := range messages {
		if message.Role == "user" && strings.TrimSpace(message.Content) != "" {
			return true
		}
	}

	return false
}

func chunkText(chunk geminiChunk) string {
	var builder strings.Builder

	for _, candidate := range chunk.Candidates {
		for _, part := range candidate.Content.Parts {
			if part.Thought || strings.TrimSpace(part.Text) == "" {
				continue
			}
			builder.WriteString(part.Text)
		}
	}

	return builder.String()
}
