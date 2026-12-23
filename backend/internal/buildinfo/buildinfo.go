// Package buildinfo holds values injected at build time.
package buildinfo

// Version is the application build version. Override with:
//
//	-ldflags "-X pos-platform/backend/internal/buildinfo.Version=1.2.3"
var Version = "dev"
