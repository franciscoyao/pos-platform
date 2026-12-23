package api

import (
	"context"
	"encoding/json"
	"errors"
	"fmt"
	"log/slog"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgtype"
	"github.com/jackc/pgx/v5/pgxpool"

	"pos-platform/backend/internal/database/sqlc"
)

func backfillMenuSnapshot(ctx context.Context, pool *pgxpool.Pool, menuID uuid.UUID) (bool, int32, error) {
	tx, err := pool.Begin(ctx)
	if err != nil {
		return false, 0, err
	}
	defer func() { _ = tx.Rollback(ctx) }()

	if _, err := tx.Exec(ctx, "SELECT pg_advisory_xact_lock(hashtext($1))", "menu:"+menuID.String()); err != nil {
		return false, 0, err
	}
	q := sqlc.New(pool).WithTx(tx)
	menu, err := q.GetMenuForUpdate(ctx, menuID)
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			return false, 0, nil
		}
		return false, 0, err
	}
	if menu.Status != "published" {
		return false, 0, nil
	}
	version := menu.PublishedVersion
	if version <= 0 {
		version = 1
		updated, err := q.SetMenuStatus(ctx, sqlc.SetMenuStatusParams{
			ID: menuID, Status: "published", PublishedVersion: version,
		})
		if err != nil {
			return false, 0, err
		}
		menu = updated
	}
	if _, err := q.GetMenuVersion(ctx, sqlc.GetMenuVersionParams{MenuID: menuID, Version: version}); err == nil {
		if err := tx.Commit(ctx); err != nil {
			return false, 0, err
		}
		return false, version, nil
	} else if !errors.Is(err, pgx.ErrNoRows) {
		return false, 0, err
	}
	snap, err := buildMenuSnapshot(ctx, q, menuID)
	if err != nil {
		return false, 0, err
	}
	payload, err := json.Marshal(snap)
	if err != nil {
		return false, 0, err
	}
	if _, err := q.InsertMenuVersion(ctx, sqlc.InsertMenuVersionParams{
		MenuID: menuID, Version: version, Note: "Initial snapshot backfill", Snapshot: payload,
		CreatedBy: pgtype.UUID{},
	}); err != nil {
		return false, 0, err
	}
	if err := tx.Commit(ctx); err != nil {
		return false, 0, err
	}
	return true, version, nil
}

// BackfillPublishedMenuSnapshots creates missing snapshots for published menus
// without modifying working-copy menu data.
func BackfillPublishedMenuSnapshots(ctx context.Context, pool *pgxpool.Pool, logger *slog.Logger) (int, error) {
	q := sqlc.New(pool)
	ids, err := q.ListMenuIDsMissingPublishedSnapshot(ctx)
	if err != nil {
		return 0, err
	}
	count := 0
	for _, id := range ids {
		created, version, err := backfillMenuSnapshot(ctx, pool, id)
		if err != nil {
			return count, fmt.Errorf("backfill published menu snapshot %s: %w", id, err)
		}
		if created {
			count++
			if logger != nil {
				logger.Info("backfilled published menu snapshot", "menu_id", id.String(), "version", version)
			}
		}
	}
	return count, nil
}
