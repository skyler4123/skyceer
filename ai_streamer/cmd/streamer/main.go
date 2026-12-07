package main

import (
	"log"
	"net/http"
	"time"

	"skyceer/ai_streamer/internal/config"
	"skyceer/ai_streamer/internal/controlplane"
	"skyceer/ai_streamer/internal/httpapi"
	"skyceer/ai_streamer/internal/providers"
)

func main() {
	cfg, err := config.Load()
	if err != nil {
		log.Fatal(err)
	}

	control := controlplane.New(cfg.RailsInternalURL, cfg.InternalServiceSecret, cfg.SetupCacheTTL)
	server := httpapi.New(cfg, control, providers.New)
	httpServer := &http.Server{
		Addr:              ":" + cfg.Port,
		Handler:           server.Routes(),
		ReadHeaderTimeout: 5 * time.Second,
	}

	log.Printf("ai-streamer listening on :%s", cfg.Port)
	if err := httpServer.ListenAndServe(); err != nil && err != http.ErrServerClosed {
		log.Fatal(err)
	}
}
