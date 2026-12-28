// Package config loads runtime configuration from environment variables.
package config

import (
	"fmt"
	"net"
	"net/url"
	"os"
	"strconv"
	"strings"
)

// Defaults match the local development stack in docker-compose.yml.
const (
	DefaultEnv        = "development"
	DefaultHTTPAddr   = ":8080"
	DefaultDBHost     = "localhost"
	DefaultDBPort     = 5432
	DefaultDBUser     = "pos"
	DefaultDBPassword = "pos_local_dev_password"
	DefaultDBName     = "pos_platform"
	DefaultDBSSLMode  = "disable"
	DefaultDBMaxConns = 32
)

// Config is the full runtime configuration of the API process.
type Config struct {
	Env              string
	HTTPAddr         string
	CustomerBaseURL  string
	CustomerBaseURLs map[string]string
	DB               DB
}

// DB describes how to reach PostgreSQL.
type DB struct {
	Host     string
	Port     int
	User     string
	Password string
	Name     string
	SSLMode  string
	MaxConns int32
}

// Load reads configuration from the environment, falling back to local
// development defaults so the API can be started with zero configuration.
func Load() (Config, error) {
	port, err := strconv.Atoi(getenv("DB_PORT", strconv.Itoa(DefaultDBPort)))
	if err != nil {
		return Config{}, fmt.Errorf("DB_PORT must be a number: %w", err)
	}
	maxConns, err := strconv.Atoi(getenv("DB_MAX_CONNS", strconv.Itoa(DefaultDBMaxConns)))
	if err != nil || maxConns <= 0 {
		return Config{}, fmt.Errorf("DB_MAX_CONNS must be a positive number")
	}

	baseURL := strings.TrimRight(getenv("CUSTOMER_BASE_URL", "http://localhost"), "/")
	baseURLs := map[string]string{}
	for _, slug := range []string{"brasa-de-miraflores", "brasa-quente"} {
		envKey := "CUSTOMER_BASE_URL_" + strings.ToUpper(strings.ReplaceAll(slug, "-", "_"))
		baseURLs[slug] = getenv(envKey, baseURL+"/"+slug)
	}

	return Config{
		Env:              getenv("APP_ENV", DefaultEnv),
		HTTPAddr:         getenv("HTTP_ADDR", DefaultHTTPAddr),
		CustomerBaseURL:  baseURL,
		CustomerBaseURLs: baseURLs,
		DB: DB{
			Host:     getenv("DB_HOST", DefaultDBHost),
			Port:     port,
			User:     getenv("DB_USER", DefaultDBUser),
			Password: getenv("DB_PASSWORD", DefaultDBPassword),
			Name:     getenv("DB_NAME", DefaultDBName),
			SSLMode:  getenv("DB_SSLMODE", DefaultDBSSLMode),
			MaxConns: int32(maxConns),
		},
	}, nil
}

// DSN returns a libpq-style connection URL safe for any user/password characters.
func (d DB) DSN() string {
	query := url.Values{}
	query.Set("sslmode", d.SSLMode)
	query.Set("connect_timeout", "5")

	u := url.URL{
		Scheme:   "postgres",
		User:     url.UserPassword(d.User, d.Password),
		Host:     net.JoinHostPort(d.Host, strconv.Itoa(d.Port)),
		Path:     "/" + d.Name,
		RawQuery: query.Encode(),
	}
	return u.String()
}

func getenv(key, fallback string) string {
	if v := os.Getenv(key); v != "" {
		return v
	}
	return fallback
}
