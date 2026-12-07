package config

import (
	"testing"
	"time"
)

func TestLoadUsesDefaults(t *testing.T) {
	for _, key := range []string{
		"PORT", "ALLOWED_ORIGINS", "RAILS_INTERNAL_URL", "STREAM_JWT_SECRET",
		"INTERNAL_SERVICE_SECRET", "SETUP_CACHE_TTL", "MAX_BODY_BYTES",
		"MAX_MESSAGES", "MAX_MESSAGE_CHARS", "MAX_TOTAL_CHARS", "HEARTBEAT_INTERVAL",
	} {
		t.Setenv(key, "")
	}
	t.Setenv("STREAM_JWT_SECRET", "jwt-secret")
	t.Setenv("INTERNAL_SERVICE_SECRET", "internal-secret")

	cfg, err := Load()
	if err != nil {
		t.Fatalf("Load: %v", err)
	}
	if cfg.Port != "4100" || cfg.RailsInternalURL != "http://host.docker.internal:3000" {
		t.Fatalf("unexpected defaults: %+v", cfg)
	}
	if cfg.SetupCacheTTL != 60*time.Second || cfg.HeartbeatInterval != 15*time.Second {
		t.Fatalf("unexpected durations: %+v", cfg)
	}
	if cfg.MaxBodyBytes != 65536 || cfg.MaxMessages != 24 || cfg.MaxMessageChars != 4000 || cfg.MaxTotalChars != 24000 {
		t.Fatalf("unexpected limits: %+v", cfg)
	}
	if !cfg.OriginAllowed("http://localhost:3000") {
		t.Fatal("expected localhost origin to be allowed")
	}
	if cfg.OriginAllowed("https://evil.example") {
		t.Fatal("expected unknown origin to be rejected")
	}
}

func TestLoadRequiresSecrets(t *testing.T) {
	t.Setenv("STREAM_JWT_SECRET", "")
	t.Setenv("INTERNAL_SERVICE_SECRET", "")

	if _, err := Load(); err == nil {
		t.Fatal("expected missing secrets to fail")
	}
}

func TestLoadRejectsInvalidLimit(t *testing.T) {
	t.Setenv("STREAM_JWT_SECRET", "jwt")
	t.Setenv("INTERNAL_SERVICE_SECRET", "internal")
	t.Setenv("MAX_BODY_BYTES", "nope")

	if _, err := Load(); err == nil {
		t.Fatal("expected invalid limit to fail")
	}
}
