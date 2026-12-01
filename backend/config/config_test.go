package config

import (
	"os"
	"testing"

	"github.com/stretchr/testify/assert"
)

func TestGetConfigDefaults(t *testing.T) {
	// Clear any existing env
	os.Unsetenv("APP_PORT")
	os.Unsetenv("IS_DEVELOPMENT")

	// Set minimal required env
	os.Setenv("DB_USERNAME", "testuser")
	os.Setenv("DB_PASSWORD", "testpass")
	os.Setenv("DB_NAME", "testdb")

	cfg := GetConfig()

	assert.Equal(t, "testuser", cfg.DB.Username)
	assert.Equal(t, "testpass", cfg.DB.Password)
	assert.Equal(t, "testdb", cfg.DB.Db)
	assert.Equal(t, "postgres", cfg.DB.Dialect)
}

func TestGetConfigPort(t *testing.T) {
	os.Setenv("APP_PORT", "127.0.0.1:8080")
	os.Setenv("DB_USERNAME", "user")
	os.Setenv("DB_PASSWORD", "pass")
	os.Setenv("DB_NAME", "db")

	cfg := GetConfig()
	assert.Equal(t, "127.0.0.1:8080", cfg.Port)
}

func TestLoadTestEnv(t *testing.T) {
	// Create a temporary .env.testing file
	cwd, _ := os.Getwd()
	envPath := cwd + "/../../.env.testing"

	// Only test if .env.testing exists
	if _, err := os.Stat(envPath); err == nil {
		cfg := LoadTestEnv()
		assert.Equal(t, "testing", cfg.Env)
	}
}
