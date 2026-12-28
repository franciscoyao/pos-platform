package config

import "testing"

func TestLoadDBMaxConns(t *testing.T) {
	t.Run("default", func(t *testing.T) {
		t.Setenv("DB_MAX_CONNS", "")
		cfg, err := Load()
		if err != nil {
			t.Fatalf("Load() error = %v", err)
		}
		if cfg.DB.MaxConns != DefaultDBMaxConns {
			t.Fatalf("MaxConns = %d, want %d", cfg.DB.MaxConns, DefaultDBMaxConns)
		}
	})

	t.Run("custom", func(t *testing.T) {
		t.Setenv("DB_MAX_CONNS", "48")
		cfg, err := Load()
		if err != nil {
			t.Fatalf("Load() error = %v", err)
		}
		if cfg.DB.MaxConns != 48 {
			t.Fatalf("MaxConns = %d, want 48", cfg.DB.MaxConns)
		}
	})

	for _, value := range []string{"0", "-5", "not-a-number"} {
		t.Run("invalid_"+value, func(t *testing.T) {
			t.Setenv("DB_MAX_CONNS", value)
			if _, err := Load(); err == nil {
				t.Fatalf("Load() with DB_MAX_CONNS=%q succeeded, want error", value)
			}
		})
	}
}
