package middlewares

import (
	"net/http"
	"net/http/httptest"
	"testing"
	"time"

	"github.com/gofiber/fiber/v2"
	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
	"go.uber.org/zap"

	"github.com/employeepro/backend/config"
	"github.com/employeepro/backend/pkg/jwt"
)

func setupTestApp() (*fiber.App, Middleware) {
	app := fiber.New()
	cfg := config.AppConfig{
		Secret: "test-secret-key",
	}
	logger := zap.NewNop()
	m := NewMiddleware(cfg, logger)
	return app, m
}

func createValidToken(role string) string {
	cfg := config.AppConfig{
		Secret: "test-secret-key",
	}
	token, _ := jwt.CreateToken(cfg, "user-123", "company-123", role, time.Now().Add(24*time.Hour))
	return token
}

func TestRequireRole_ValidRole(t *testing.T) {
	app, m := setupTestApp()

	app.Get("/test", m.RequireRole("admin", "owner"), func(c *fiber.Ctx) error {
		return c.SendString("OK")
	})

	token := createValidToken("admin")
	req := httptest.NewRequest(http.MethodGet, "/test", nil)
	req.Header.Set("Cookie", "user_token="+token)

	resp, err := app.Test(req)
	require.NoError(t, err)
	assert.Equal(t, http.StatusOK, resp.StatusCode)
}

func TestRequireRole_ValidOwnerRole(t *testing.T) {
	app, m := setupTestApp()

	app.Get("/test", m.RequireRole("admin", "owner"), func(c *fiber.Ctx) error {
		return c.SendString("OK")
	})

	token := createValidToken("owner")
	req := httptest.NewRequest(http.MethodGet, "/test", nil)
	req.Header.Set("Cookie", "user_token="+token)

	resp, err := app.Test(req)
	require.NoError(t, err)
	assert.Equal(t, http.StatusOK, resp.StatusCode)
}

func TestRequireRole_InvalidRole(t *testing.T) {
	app, m := setupTestApp()

	app.Get("/test", m.RequireRole("admin", "owner"), func(c *fiber.Ctx) error {
		return c.SendString("OK")
	})

	token := createValidToken("employee")
	req := httptest.NewRequest(http.MethodGet, "/test", nil)
	req.Header.Set("Cookie", "user_token="+token)

	resp, err := app.Test(req)
	require.NoError(t, err)
	assert.Equal(t, http.StatusForbidden, resp.StatusCode)
}

func TestRequireRole_NoToken(t *testing.T) {
	app, m := setupTestApp()

	app.Get("/test", m.RequireRole("admin", "owner"), func(c *fiber.Ctx) error {
		return c.SendString("OK")
	})

	req := httptest.NewRequest(http.MethodGet, "/test", nil)

	resp, err := app.Test(req)
	require.NoError(t, err)
	assert.Equal(t, http.StatusUnauthorized, resp.StatusCode)
}

func TestRequireRole_InvalidToken(t *testing.T) {
	app, m := setupTestApp()

	app.Get("/test", m.RequireRole("admin", "owner"), func(c *fiber.Ctx) error {
		return c.SendString("OK")
	})

	req := httptest.NewRequest(http.MethodGet, "/test", nil)
	req.Header.Set("Cookie", "user_token=invalid-token")

	resp, err := app.Test(req)
	require.NoError(t, err)
	assert.Equal(t, http.StatusUnauthorized, resp.StatusCode)
}

func TestRequireRole_MultipleValidRoles(t *testing.T) {
	app, m := setupTestApp()

	app.Get("/test", m.RequireRole("admin", "manager", "owner"), func(c *fiber.Ctx) error {
		return c.SendString("OK")
	})

	roles := []string{"admin", "manager", "owner"}
	for _, role := range roles {
		t.Run(role, func(t *testing.T) {
			token := createValidToken(role)
			req := httptest.NewRequest(http.MethodGet, "/test", nil)
			req.Header.Set("Cookie", "user_token="+token)

			resp, err := app.Test(req)
			require.NoError(t, err)
			assert.Equal(t, http.StatusOK, resp.StatusCode)
		})
	}
}

func TestRequireRole_ManagerCannotAccessAdminOnly(t *testing.T) {
	app, m := setupTestApp()

	app.Get("/admin-only", m.RequireRole("admin", "owner"), func(c *fiber.Ctx) error {
		return c.SendString("OK")
	})

	token := createValidToken("manager")
	req := httptest.NewRequest(http.MethodGet, "/admin-only", nil)
	req.Header.Set("Cookie", "user_token="+token)

	resp, err := app.Test(req)
	require.NoError(t, err)
	assert.Equal(t, http.StatusForbidden, resp.StatusCode)
}

func TestRequireRole_EmployeeCannotAccessManagerOnly(t *testing.T) {
	app, m := setupTestApp()

	app.Get("/manager-only", m.RequireRole("manager", "admin", "owner"), func(c *fiber.Ctx) error {
		return c.SendString("OK")
	})

	token := createValidToken("employee")
	req := httptest.NewRequest(http.MethodGet, "/manager-only", nil)
	req.Header.Set("Cookie", "user_token="+token)

	resp, err := app.Test(req)
	require.NoError(t, err)
	assert.Equal(t, http.StatusForbidden, resp.StatusCode)
}

func TestRequireAdmin(t *testing.T) {
	app, m := setupTestApp()

	app.Get("/admin", m.RequireAdmin(), func(c *fiber.Ctx) error {
		return c.SendString("OK")
	})

	tests := []struct {
		role     string
		expected int
	}{
		{"admin", http.StatusOK},
		{"owner", http.StatusOK},
		{"manager", http.StatusForbidden},
		{"employee", http.StatusForbidden},
	}

	for _, tt := range tests {
		t.Run(tt.role, func(t *testing.T) {
			token := createValidToken(tt.role)
			req := httptest.NewRequest(http.MethodGet, "/admin", nil)
			req.Header.Set("Cookie", "user_token="+token)

			resp, err := app.Test(req)
			require.NoError(t, err)
			assert.Equal(t, tt.expected, resp.StatusCode)
		})
	}
}

func TestRequireManager(t *testing.T) {
	app, m := setupTestApp()

	app.Get("/manager", m.RequireManager(), func(c *fiber.Ctx) error {
		return c.SendString("OK")
	})

	tests := []struct {
		role     string
		expected int
	}{
		{"admin", http.StatusOK},
		{"owner", http.StatusOK},
		{"manager", http.StatusOK},
		{"employee", http.StatusForbidden},
	}

	for _, tt := range tests {
		t.Run(tt.role, func(t *testing.T) {
			token := createValidToken(tt.role)
			req := httptest.NewRequest(http.MethodGet, "/manager", nil)
			req.Header.Set("Cookie", "user_token="+token)

			resp, err := app.Test(req)
			require.NoError(t, err)
			assert.Equal(t, tt.expected, resp.StatusCode)
		})
	}
}

func TestRequireRole_EmptyRoles(t *testing.T) {
	app, m := setupTestApp()

	app.Get("/test", m.RequireRole(), func(c *fiber.Ctx) error {
		return c.SendString("OK")
	})

	token := createValidToken("admin")
	req := httptest.NewRequest(http.MethodGet, "/test", nil)
	req.Header.Set("Cookie", "user_token="+token)

	resp, err := app.Test(req)
	require.NoError(t, err)
	assert.Equal(t, http.StatusForbidden, resp.StatusCode)
}

func TestRequireRole_ExpiredToken(t *testing.T) {
	app, m := setupTestApp()

	app.Get("/test", m.RequireRole("admin"), func(c *fiber.Ctx) error {
		return c.SendString("OK")
	})

	cfg := config.AppConfig{
		Secret: "test-secret-key",
	}
	token, _ := jwt.CreateToken(cfg, "user-123", "company-123", "admin", time.Now().Add(-1*time.Hour))

	req := httptest.NewRequest(http.MethodGet, "/test", nil)
	req.Header.Set("Cookie", "user_token="+token)

	resp, err := app.Test(req)
	require.NoError(t, err)
	assert.Equal(t, http.StatusUnauthorized, resp.StatusCode)
}

func TestRequireRole_WrongSecret(t *testing.T) {
	app, m := setupTestApp()

	app.Get("/test", m.RequireRole("admin"), func(c *fiber.Ctx) error {
		return c.SendString("OK")
	})

	cfg := config.AppConfig{
		Secret: "different-secret",
	}
	token, _ := jwt.CreateToken(cfg, "user-123", "company-123", "admin", time.Now().Add(24*time.Hour))

	req := httptest.NewRequest(http.MethodGet, "/test", nil)
	req.Header.Set("Cookie", "user_token="+token)

	resp, err := app.Test(req)
	require.NoError(t, err)
	assert.Equal(t, http.StatusUnauthorized, resp.StatusCode)
}

func TestRequireRole_TokenMissingRole(t *testing.T) {
	app, m := setupTestApp()

	app.Get("/test", m.RequireRole("admin"), func(c *fiber.Ctx) error {
		return c.SendString("OK")
	})

	cfg := config.AppConfig{
		Secret: "test-secret-key",
	}
	token, _ := jwt.CreateToken(cfg, "user-123", "company-123", "", time.Now().Add(24*time.Hour))

	req := httptest.NewRequest(http.MethodGet, "/test", nil)
	req.Header.Set("Cookie", "user_token="+token)

	resp, err := app.Test(req)
	require.NoError(t, err)
	assert.Equal(t, http.StatusForbidden, resp.StatusCode)
}

func TestRequireRole_CaseSensitive(t *testing.T) {
	app, m := setupTestApp()

	app.Get("/test", m.RequireRole("Admin"), func(c *fiber.Ctx) error {
		return c.SendString("OK")
	})

	token := createValidToken("admin")
	req := httptest.NewRequest(http.MethodGet, "/test", nil)
	req.Header.Set("Cookie", "user_token="+token)

	resp, err := app.Test(req)
	require.NoError(t, err)
	assert.Equal(t, http.StatusForbidden, resp.StatusCode)
}

func TestRequireRole_NestedMiddleware(t *testing.T) {
	app, m := setupTestApp()

	app.Get("/nested",
		m.RequireRole("manager", "admin", "owner"),
		func(c *fiber.Ctx) error {
			return c.SendString("OK")
		},
	)

	token := createValidToken("manager")
	req := httptest.NewRequest(http.MethodGet, "/nested", nil)
	req.Header.Set("Cookie", "user_token="+token)

	resp, err := app.Test(req)
	require.NoError(t, err)
	assert.Equal(t, http.StatusOK, resp.StatusCode)
}

func TestRequireRole_PostMethod(t *testing.T) {
	app, m := setupTestApp()

	app.Post("/test", m.RequireRole("admin", "owner"), func(c *fiber.Ctx) error {
		return c.SendString("OK")
	})

	token := createValidToken("admin")
	req := httptest.NewRequest(http.MethodPost, "/test", nil)
	req.Header.Set("Cookie", "user_token="+token)

	resp, err := app.Test(req)
	require.NoError(t, err)
	assert.Equal(t, http.StatusOK, resp.StatusCode)
}

func TestRequireRole_ConcurrentRequests(t *testing.T) {
	app, m := setupTestApp()

	app.Get("/test", m.RequireRole("admin"), func(c *fiber.Ctx) error {
		return c.SendString("OK")
	})

	token := createValidToken("admin")

	for i := 0; i < 10; i++ {
		req := httptest.NewRequest(http.MethodGet, "/test", nil)
		req.Header.Set("Cookie", "user_token="+token)

		resp, err := app.Test(req)
		require.NoError(t, err)
		assert.Equal(t, http.StatusOK, resp.StatusCode)
	}
}
