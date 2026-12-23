// Package db exposes the SQL migrations and sqlc queries that live in this directory.
package db

import "embed"

// Migrations contains every goose migration, embedded into the API binary so the
// running server can apply pending migrations on startup.
//
//go:embed migrations/*.sql
var Migrations embed.FS
