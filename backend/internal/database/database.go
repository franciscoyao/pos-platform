// Package database manages the PostgreSQL connection pool and schema migrations.
package database

import (
	"context"
	"fmt"
	"log/slog"
	"time"

	"github.com/jackc/pgx/v5/pgxpool"

	"pos-platform/backend/internal/config"
)

// Connect creates a connection pool and waits until PostgreSQL accepts
// connections or ctx expires. Waiting makes container and server startups
// tolerant of a database that is still booting.
func Connect(ctx context.Context, cfg config.DB, logger *slog.Logger) (*pgxpool.Pool, error) {
	poolCfg, err := pgxpool.ParseConfig(cfg.DSN())
	if err != nil {
		return nil, fmt.Errorf("parse database config: %w", err)
	}
	if cfg.MaxConns > 0 {
		poolCfg.MaxConns = cfg.MaxConns
	}

	pool, err := pgxpool.NewWithConfig(ctx, poolCfg)
	if err != nil {
		return nil, fmt.Errorf("create connection pool: %w", err)
	}

	var lastErr error
	for {
		pingCtx, cancel := context.WithTimeout(ctx, 3*time.Second)
		lastErr = pool.Ping(pingCtx)
		cancel()
		if lastErr == nil {
			logger.Info("connected to database", "host", cfg.Host, "port", cfg.Port, "database", cfg.Name)
			return pool, nil
		}

		select {
		case <-ctx.Done():
			pool.Close()
			return nil, fmt.Errorf("database %s:%d/%s not reachable: %w", cfg.Host, cfg.Port, cfg.Name, lastErr)
		case <-time.After(time.Second):
			logger.Warn("database not ready, retrying", "error", lastErr)
		}
	}
}
