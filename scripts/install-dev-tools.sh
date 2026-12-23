#!/bin/sh
# Install the pinned developer-only Go tools into $(go env GOPATH)/bin.
# Not needed to run the stack - only to regenerate sqlc code or run the goose CLI.
set -eu

SQLC_VERSION=v1.31.1
GOOSE_VERSION=v3.30.2

go install "github.com/sqlc-dev/sqlc/cmd/sqlc@${SQLC_VERSION}"
go install "github.com/pressly/goose/v3/cmd/goose@${GOOSE_VERSION}"

bin="$(go env GOPATH)/bin"
echo "Installed sqlc ${SQLC_VERSION} and goose ${GOOSE_VERSION} into ${bin}"
echo "Add it to PATH if needed:  export PATH=\"${bin}:\$PATH\""
