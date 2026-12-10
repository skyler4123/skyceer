package main

import (
	"bufio"
	"bytes"
	"context"
	"encoding/json"
	"errors"
	"fmt"
	"io"
	"log"
	"net/http"
	"net/url"
	"slices"
	"sort"
	"strings"
	"time"
)

// Message is the canonical inbound message shape. Roles are "user" and
// "assistant" (deep-chat's "ai" is translated by the browser controller).
type Message struct {
	Role    string `json:"role"`
	Content string `json:"content"`
}

var (
	geminiMaxAttempts = 3
	geminiRetryDelay  = 500 * time.Millisecond
	geminiRetrySleep  = time.Sleep
)

func newGeminiHTTPClient() *http.Client {
	transport := http.DefaultTransport.(*http.Transport).Clone()
	transport.ResponseHeaderTimeout = 30 * time.Second
	return &http.Client{Transport: transport}
}

var geminiClient = newGeminiHTTPClient()

type geminiPart struct {
	Text    string `json:"text"`
	Thought bool   `json:"thought"`
}

type geminiCandidate struct {
	Content struct {
		Parts []geminiPart `json:"parts"`
	} `json:"content"`
	FinishReason string `json:"finishReason"`
}

type geminiChunk struct {
	Candidates     []geminiCandidate `json:"candidates"`
	PromptFeedback struct {
		BlockReason string `json:"blockReason"`
	} `json:"promptFeedback"`
	UsageMetadata struct {
		PromptTokenCount     int `json:"promptTokenCount"`
		CandidatesTokenCount int `json:"candidatesTokenCount"`
		TotalTokenCount      int `json:"totalTokenCount"`
	} `json:"usageMetadata"`
}

// Usage is the provider token count for one answer. It is logged and surfaced
// on the admin status block; it is not persisted.
type Usage struct {
	InputTokens  int `json:"input_tokens"`
	OutputTokens int `json:"output_tokens"`
	TotalTokens  int `json:"total_tokens"`
}

// providerStatusError carries the provider HTTP status so the stream can tell a
// rejected key (401/403) from a transient failure.
type providerStatusError struct {
	status  int
	message string
}

func (e *providerStatusError) Error() string { return e.message }

func isProviderAuthError(err error) bool {
	var providerErr *providerStatusError
	if !errors.As(err, &providerErr) {
		return false
	}

	return providerErr.status == http.StatusUnauthorized || providerErr.status == http.StatusForbidden
}

type geminiContent struct {
	Role  string       `json:"role,omitempty"`
	Parts []geminiPart `json:"parts"`
}

type geminiRequest struct {
	Contents          []geminiContent `json:"contents"`
	SystemInstruction *geminiContent  `json:"systemInstruction,omitempty"`
	GenerationConfig  map[string]any  `json:"generationConfig,omitempty"`
}

// streamGemini calls the Gemini SSE endpoint and emits only text deltas. The
// caller owns the response writer and decides when to send the done event.
func (setup *SessionSetup) streamGemini(ctx context.Context, messages []Message, emit func(Chunk) error) error {
	requestURL := strings.TrimRight(setup.BaseURL, "/") +
		"/models/" + url.PathEscape(setup.Model) + ":streamGenerateContent?alt=sse"

	newRequest := func() (*http.Request, error) {
		body, err := json.Marshal(setup.geminiBody(messages))
		if err != nil {
			return nil, errors.New("The AI assistant could not prepare the request.")
		}

		request, err := http.NewRequestWithContext(ctx, http.MethodPost, requestURL, bytes.NewReader(body))
		if err != nil {
			return nil, errors.New("The AI assistant is unavailable.")
		}

		request.Header.Set("Content-Type", "application/json")
		request.Header.Set("Accept", "text/event-stream")
		request.Header.Set("x-goog-api-key", setup.APIKey)
		return request, nil
	}

	var response *http.Response
	for attempt := 1; attempt <= geminiMaxAttempts; attempt++ {
		request, err := newRequest()
		if err != nil {
			return err
		}

		response, err = geminiClient.Do(request)
		if err != nil {
			if ctx.Err() != nil {
				return ctx.Err()
			}
			if attempt == geminiMaxAttempts {
				return errors.New("The AI assistant is unavailable.")
			}

			log.Printf("gemini request failed attempt=%d/%d: %v", attempt, geminiMaxAttempts, err)
			geminiRetrySleep(time.Duration(attempt) * geminiRetryDelay)
			continue
		}

		if response.StatusCode == http.StatusOK {
			break
		}

		providerErr := providerError(response)
		status := response.StatusCode
		response.Body.Close()
		response = nil

		if !retryableStatus(status) || attempt == geminiMaxAttempts {
			return providerErr
		}

		log.Printf("gemini busy status=%d attempt=%d/%d", status, attempt, geminiMaxAttempts)
		geminiRetrySleep(time.Duration(attempt) * geminiRetryDelay)
	}

	if response == nil {
		return errors.New("The AI assistant is unavailable.")
	}
	defer response.Body.Close()

	return parseGeminiStream(response.Body, emit, setup.OnUsage)
}

func (setup *SessionSetup) geminiBody(messages []Message) geminiRequest {
	contents := make([]geminiContent, 0, len(messages))
	for _, message := range messages {
		role := "user"
		if message.Role == "assistant" {
			role = "model"
		}
		contents = append(contents, geminiContent{
			Role:  role,
			Parts: []geminiPart{{Text: message.Content}},
		})
	}

	request := geminiRequest{
		Contents: contents,
		GenerationConfig: map[string]any{
			"maxOutputTokens": setup.MaxOutputTokens,
		},
	}

	if setup.Temperature > 0 {
		request.GenerationConfig["temperature"] = setup.Temperature
	}

	if setup.SystemPrompt != "" {
		request.SystemInstruction = &geminiContent{
			Parts: []geminiPart{{Text: setup.SystemPrompt}},
		}
	}

	return request
}

type ModelInfo struct {
	ID               string   `json:"id"`
	Name             string   `json:"name"`
	InputTokenLimit  int      `json:"input_token_limit"`
	OutputTokenLimit int      `json:"output_token_limit"`
	SupportedMethods []string `json:"supported_methods"`
}

type geminiModel struct {
	Name                       string   `json:"name"`
	DisplayName                string   `json:"displayName"`
	InputTokenLimit            int      `json:"inputTokenLimit"`
	OutputTokenLimit           int      `json:"outputTokenLimit"`
	SupportedGenerationMethods []string `json:"supportedGenerationMethods"`
}

type geminiModelsResponse struct {
	Models        []geminiModel `json:"models"`
	NextPageToken string        `json:"nextPageToken"`
}

// listGeminiModels is the connection check: it proves the key works and reports
// the token limits of every chat-capable model. Gemini does not expose quota or
// billing for an API key.
func listGeminiModels(ctx context.Context, config SessionConfig) ([]ModelInfo, error) {
	models := []ModelInfo{}
	pageToken := ""

	for {
		query := url.Values{"pageSize": []string{"1000"}}
		if pageToken != "" {
			query.Set("pageToken", pageToken)
		}

		endpoint := strings.TrimRight(config.BaseURL, "/") + "/models?" + query.Encode()
		request, err := http.NewRequestWithContext(ctx, http.MethodGet, endpoint, nil)
		if err != nil {
			return nil, errors.New("The AI assistant is unavailable.")
		}

		request.Header.Set("Accept", "application/json")
		request.Header.Set("x-goog-api-key", config.APIKey)

		response, err := geminiClient.Do(request)
		if err != nil {
			return nil, errors.New("The AI assistant is unavailable.")
		}

		if response.StatusCode != http.StatusOK {
			providerErr := providerError(response)
			response.Body.Close()
			return nil, providerErr
		}

		var body geminiModelsResponse
		decodeErr := json.NewDecoder(io.LimitReader(response.Body, 4<<20)).Decode(&body)
		response.Body.Close()
		if decodeErr != nil {
			return nil, errors.New("The AI assistant is unavailable.")
		}

		for _, model := range body.Models {
			if !slices.Contains(model.SupportedGenerationMethods, "generateContent") {
				continue
			}
			models = append(models, ModelInfo{
				ID:               strings.TrimPrefix(model.Name, "models/"),
				Name:             model.DisplayName,
				InputTokenLimit:  model.InputTokenLimit,
				OutputTokenLimit: model.OutputTokenLimit,
				SupportedMethods: model.SupportedGenerationMethods,
			})
		}

		if body.NextPageToken == "" {
			break
		}
		pageToken = body.NextPageToken
	}

	sort.Slice(models, func(left, right int) bool { return models[left].ID < models[right].ID })

	return models, nil
}

func providerError(response *http.Response) error {
	_, _ = io.Copy(io.Discard, io.LimitReader(response.Body, 64<<10))

	switch response.StatusCode {
	case http.StatusTooManyRequests:
		return &providerStatusError{status: response.StatusCode, message: "The AI has reached its usage limit. Try again later or ask your administrator."}
	case http.StatusInternalServerError, http.StatusBadGateway, http.StatusServiceUnavailable, http.StatusGatewayTimeout:
		return &providerStatusError{status: response.StatusCode, message: "The AI is busy right now. Try again in a moment."}
	case http.StatusUnauthorized, http.StatusForbidden:
		return &providerStatusError{status: response.StatusCode, message: "The AI provider rejected the request."}
	default:
		return &providerStatusError{status: response.StatusCode, message: fmt.Sprintf("The AI assistant is unavailable (HTTP %d).", response.StatusCode)}
	}
}

func retryableStatus(status int) bool {
	switch status {
	case http.StatusInternalServerError, http.StatusBadGateway, http.StatusServiceUnavailable, http.StatusGatewayTimeout:
		return true
	default:
		return false
	}
}

func parseGeminiStream(reader io.Reader, emit func(Chunk) error, onUsage func(Usage)) error {
	scanner := bufio.NewScanner(reader)
	scanner.Buffer(make([]byte, 64<<10), 1<<20)

	emitted := false

	for scanner.Scan() {
		line := scanner.Text()
		if !strings.HasPrefix(line, "data:") {
			continue
		}

		payload := strings.TrimSpace(strings.TrimPrefix(line, "data:"))
		if payload == "" || payload == "[DONE]" {
			continue
		}

		var chunk geminiChunk
		if err := json.Unmarshal([]byte(payload), &chunk); err != nil {
			continue
		}

		if chunk.PromptFeedback.BlockReason != "" {
			return errors.New("The AI could not answer that request.")
		}

		if onUsage != nil && (chunk.UsageMetadata.TotalTokenCount > 0 || chunk.UsageMetadata.PromptTokenCount > 0) {
			onUsage(Usage{
				InputTokens:  chunk.UsageMetadata.PromptTokenCount,
				OutputTokens: chunk.UsageMetadata.CandidatesTokenCount,
				TotalTokens:  chunk.UsageMetadata.TotalTokenCount,
			})
		}

		for _, candidate := range chunk.Candidates {
			for _, part := range candidate.Content.Parts {
				if part.Thought || strings.TrimSpace(part.Text) == "" {
					continue
				}

				emitted = true
				if err := emit(Chunk{Text: part.Text}); err != nil {
					return err
				}
			}
		}
	}

	if err := scanner.Err(); err != nil {
		return err
	}

	if !emitted {
		return errors.New("The AI returned no answer. Try rephrasing your message.")
	}

	return nil
}
