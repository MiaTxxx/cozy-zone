package main

import (
	"context"
	"flag"
	"fmt"
	"log"
	"net/http"
	"os"
	"os/signal"
	"syscall"
	"time"

	"cozyzone-server/internal/server"
)

func main() {
	port := flag.Int("port", 7778, "TCP port for WebSocket & HTTP health API")
	maxPlayers := flag.Int("max-players", 200, "Maximum concurrent players")
	password := flag.String("password", "", "Optional room password")
	saveDir := flag.String("save-dir", "./data", "Persistent save directory")
	flag.Parse()

	srv, err := server.New(*saveDir, *password, *maxPlayers)
	if err != nil {
		log.Fatalf("Failed to initialize Cozy Zone Go server: %v", err)
	}

	mux := http.NewServeMux()
	mux.HandleFunc("/", srv.HandleStatusPage)
	mux.HandleFunc("/ws", srv.HandleWS)
	mux.HandleFunc("/health", srv.HandleHealth)
	mux.HandleFunc("/api/stats", srv.HandleHealth)

	httpSrv := &http.Server{
		Addr:              fmt.Sprintf(":%d", *port),
		Handler:           mux,
		ReadHeaderTimeout: 10 * time.Second,
	}

	// Background tick (evictions, derby timer, empty-server slow time) + 30s auto-flush
	stopCh := make(chan struct{})
	go func() {
		tick1s := time.NewTicker(1 * time.Second)
		save30s := time.NewTicker(30 * time.Second)
		defer tick1s.Stop()
		defer save30s.Stop()
		for {
			select {
			case <-stopCh:
				return
			case now := <-tick1s.C:
				srv.Tick(now.Unix(), now.UnixMilli())
			case <-save30s.C:
				srv.SaveAll()
			}
		}
	}()

	// Graceful SIGTERM / SIGINT zero-loss shutdown!
	sigCh := make(chan os.Signal, 1)
	signal.Notify(sigCh, syscall.SIGINT, syscall.SIGTERM)
	go func() {
		sig := <-sigCh
		log.Printf("[GoServer] Received %v, saving all state cleanly...", sig)
		close(stopCh)
		srv.SaveAll()
		ctx, cancel := context.WithTimeout(context.Background(), 5*time.Second)
		defer cancel()
		_ = httpSrv.Shutdown(ctx)
	}()

	log.Printf("[GoServer] Cozy Zone Hybrid Multiplayer Go Server listening on TCP :%d (/ws, /health) max=%d save-dir=%s",
		*port, *maxPlayers, *saveDir)
	if err := httpSrv.ListenAndServe(); err != nil && err != http.ErrServerClosed {
		log.Fatalf("Server error: %v", err)
	}
	log.Printf("[GoServer] Clean shutdown complete.")
}
