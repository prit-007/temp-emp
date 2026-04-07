package jwt

import (
	"testing"
	"time"

	"github.com/stretchr/testify/assert"

	"github.com/employeepro/backend/config"
)

func testConfig() config.AppConfig {
	return config.AppConfig{
		Secret: "test-secret-key-for-unit-tests",
	}
}

func TestCreateToken(t *testing.T) {
	cfg := testConfig()
	token, err := CreateToken(cfg, "user-123", "company-1", "employee", time.Now().Add(1*time.Hour))
	assert.NoError(t, err)
	assert.NotEmpty(t, token)
	assert.Contains(t, token, ".")
}

func TestParseTokenValid(t *testing.T) {
	cfg := testConfig()
	subject := "user-456"
	token, err := CreateToken(cfg, subject, "company-1", "admin", time.Now().Add(1*time.Hour))
	assert.NoError(t, err)

	parsed, err := ParseToken(cfg, token)
	assert.NoError(t, err)
	assert.Equal(t, subject, parsed.Subject())

	companyID, ok := parsed.Get("company_id")
	assert.True(t, ok)
	assert.Equal(t, "company-1", companyID)

	role, ok := parsed.Get("role")
	assert.True(t, ok)
	assert.Equal(t, "admin", role)
}

func TestParseTokenExpired(t *testing.T) {
	cfg := testConfig()
	token, err := CreateToken(cfg, "user-789", "company-1", "employee", time.Now().Add(-1*time.Hour))
	assert.NoError(t, err)

	_, err = ParseToken(cfg, token)
	assert.Error(t, err)
}

func TestParseTokenWrongSecret(t *testing.T) {
	cfg := testConfig()
	token, err := CreateToken(cfg, "user-abc", "company-1", "employee", time.Now().Add(1*time.Hour))
	assert.NoError(t, err)

	wrongCfg := config.AppConfig{Secret: "wrong-secret"}
	_, err = ParseToken(wrongCfg, token)
	assert.Error(t, err)
}

func TestParseTokenInvalidFormat(t *testing.T) {
	cfg := testConfig()
	_, err := ParseToken(cfg, "not-a-valid-jwt-token")
	assert.Error(t, err)
}

func TestCreateTokenContainsIssuer(t *testing.T) {
	cfg := testConfig()
	token, err := CreateToken(cfg, "user-xyz", "company-1", "owner", time.Now().Add(1*time.Hour))
	assert.NoError(t, err)

	parsed, err := ParseToken(cfg, token)
	assert.NoError(t, err)
	assert.Equal(t, "employeepro", parsed.Issuer())
}

func TestCreateTokenWithDifferentRoles(t *testing.T) {
	cfg := testConfig()
	roles := []string{"owner", "admin", "manager", "employee"}
	for _, role := range roles {
		token, err := CreateToken(cfg, "user-1", "company-1", role, time.Now().Add(1*time.Hour))
		assert.NoError(t, err)

		parsed, err := ParseToken(cfg, token)
		assert.NoError(t, err)
		roleVal, _ := parsed.Get("role")
		assert.Equal(t, role, roleVal)
	}
}
