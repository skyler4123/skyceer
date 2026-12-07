package providers

import "fmt"

// New resolves a provider adapter. Unknown providers fail closed.
func New(name string) (Adapter, error) {
	switch name {
	case "gemini":
		return NewGeminiAdapter(), nil
	default:
		return nil, fmt.Errorf("unknown provider: %s", name)
	}
}
