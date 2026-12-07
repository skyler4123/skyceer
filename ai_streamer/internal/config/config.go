package config

import (
	"fmt"
	"os"
	"strconv"
	"strings"
	"time"
)

// Config is the streamer's entire runtime configuration. Values come from the
// compose environment; secrets have no production defaults.
type Config struct {
	Port                 string
	AllowedOrigins       []string
	RailsInternalURL     string
	StreamJWTSecret      string
	InternalServiceSecret string
	SetupCacheTTL        time.Duration
	MaxBodyBytes         int
	MaxMessages          int
	MaxMessageChars      int
	MaxTotalChars        int
	HeartbeatInterval    time.Duration
}

// Load reads the environment once. It fails closed on missing secrets or
// malformed limits so a misconfigured container never starts half-working.
func Load() (Config, error) {
	cfg := Config{
		Port:              env("PORT", "4100"),
		AllowedOrigins:    splitOrigins(env("ALLOWED_ORIGINS", "http://localhost:3000,http://127.0.0.1:3000,http://10.88.0.2:3000")),
		RailsInternalURL:  env("RAILS_INTERNAL_URL", "http://host.docker.internal:3000"),
		StreamJWTSecret:   env("STREAM_JWT_SECRET", ""),
		InternalServiceSecret: env("INTERNAL_SERVICE_SECRET", ""),
	}

	if cfg.StreamJWTSecret == "" || cfg.InternalServiceSecret == "" {
		return Config{}, fmt.Errorf("STREAM_JWT_SECRET and INTERNAL_SERVICE_SECRET are required")
	}

	var err error
	if cfg.SetupCacheTTL, err = envDuration("SETUP_CACHE_TTL", 60*time.Second); err != nil {
		return Config{}, err
	}
	if cfg.HeartbeatInterval, err = envDuration("HEARTBEAT_INTERVAL", 15*time.Second); err != nil {
		return Config{}, err
	}
	if cfg.MaxBodyBytes, err = envInt("MAX_BODY_BYTES", 65536); err != nil {
		return Config{}, err
	}
	if cfg.MaxMessages, err = envInt("MAX_MESSAGES", 24); err != nil {
		return Config{}, err
	}
	if cfg.MaxMessageChars, err = envInt("MAX_MESSAGE_CHARS", 4000); err != nil {
		return Config{}, err
	}
	if cfg.MaxTotalChars, err = envInt("MAX_TOTAL_CHARS", 24000); err != nil {
		return Config{}, err
	}

	if len(cfg.AllowedOrigins) == 0 {
		return Config{}, fmt.Errorf("ALLOWED_ORIGINS must contain at least one origin")
	}
	if cfg.MaxBodyBytes <= 0 || cfg.MaxMessages <= 0 || cfg.MaxMessageChars <= 0 || cfg.MaxTotalChars <= 0 {
		return Config{}, fmt.Errorf("stream limits must be positive")
	}

	return cfg, nil
}

// OriginAllowed reports whether the browser origin may call the streamer.
func (c Config) OriginAllowed(origin string) bool {
	for _, allowed := range c.AllowedOrigins {
		if allowed == origin {
			return true
		}
	}
	return false
}

func env(key, fallback string) string {
	if value := strings.TrimSpace(os.Getenv(key)); value != "" {
		return value
	}
	return fallback
}

func splitOrigins(raw string) []string {
	parts := strings.Split(raw, ",")
	origins := make([]string, 0, len(parts))
	for _, part := range parts {
		if trimmed := strings.TrimSpace(part); trimmed != "" {
			origins = append(origins, trimmed)
		}
	}
	return origins
}

func envInt(key string, fallback int) (int, error) {
	raw := strings.TrimSpace(os.Getenv(key))
	if raw == "" {
		return fallback, nil
	}
	value, err := strconv.Atoi(raw)
	if err != nil {
		return 0, fmt.Errorf("%s must be an integer: %w", key, err)
	}
	return value, nil
}

func envDuration(key string, fallback time.Duration) (time.Duration, error) {
	raw := strings.TrimSpace(os.Getenv(key))
	if raw == "" {
		return fallback, nil
	}
	value, err := time.ParseDuration(raw)
	if err != nil {
		return 0, fmt.Errorf("%s must be a duration: %w", key, err)
	}
	return value, nil
}
