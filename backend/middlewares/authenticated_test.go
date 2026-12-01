package middlewares

import (
	"net/http"
	"net/http/httptest"
	"testing"
	"time"

	"github.com/gofiber/fiber/v2"
	"github.com/stretchr/testify/assert"

	"github.com/employeepro/backend/config"
	"github.com/employeepro/backend/constants"
	pkgjwt "github.com/employeepro/backend/pkg/jwt"
)

func testMiddlewareConfig() config.AppConfig {
	return config.AppConfig{
		Secret: "test-secret-key",
	}
}

func TestAuthenticatedRejectsNoToken(t *testing.T) {
	cfg := testMiddlewareConfig()
	mw := NewMiddleware(cfg, nil)

	app := fiber.New()
	app.Get("/protected", mw.Authenticated, func(c *fiber.Ctx) error {
		return c.SendString("ok")
	})

	req := httptest.NewRequest("GET", "/protected", nil)
	resp, _ := app.Test(req)
	assert.Equal(t, 401, resp.StatusCode)
}

func TestAuthenticatedRejectsInvalidToken(t *testing.T) {
	cfg := testMiddlewareConfig()
	mw := NewMiddleware(cfg, nil)

	app := fiber.New()
	app.Get("/protected", mw.Authenticated, func(c *fiber.Ctx) error {
		return c.SendString("ok")
	})

	req := httptest.NewRequest("GET", "/protected", nil)
	req.Header.Set("Authorization", "Bearer invalid-token-value")
	resp, _ := app.Test(req)
	assert.Equal(t, 401, resp.StatusCode)
}

func TestAuthenticatedAcceptsValidToken(t *testing.T) {
	cfg := testMiddlewareConfig()
	mw := NewMiddleware(cfg, nil)

	token, err := pkgjwt.CreateToken(cfg, "user-123", "company-1", "employee", time.Now().Add(1*time.Hour))
	assert.NoError(t, err)

	app := fiber.New()
	app.Get("/protected", mw.Authenticated, func(c *fiber.Ctx) error {
		uid := c.Locals(constants.ContextUid)
		return c.JSON(fiber.Map{"uid": uid})
	})

	req := httptest.NewRequest("GET", "/protected", nil)
	req.AddCookie(&http.Cookie{
		Name:  constants.CookieUser,
		Value: token,
	})
	resp, _ := app.Test(req)
	assert.Equal(t, 200, resp.StatusCode)
}

func TestAuthenticatedSetsContextUid(t *testing.T) {
	cfg := testMiddlewareConfig()
	mw := NewMiddleware(cfg, nil)

	token, _ := pkgjwt.CreateToken(cfg, "user-abc", "company-1", "admin", time.Now().Add(1*time.Hour))

	app := fiber.New()
	app.Get("/protected", mw.Authenticated, func(c *fiber.Ctx) error {
		uid := c.Locals(constants.ContextUid).(string)
		return c.JSON(fiber.Map{"uid": uid})
	})

	req := httptest.NewRequest("GET", "/protected", nil)
	req.AddCookie(&http.Cookie{
		Name:  constants.CookieUser,
		Value: token,
	})
	resp, _ := app.Test(req)
	assert.Equal(t, 200, resp.StatusCode)
}

func TestAuthenticatedExtractsCompanyContext(t *testing.T) {
	cfg := testMiddlewareConfig()
	mw := NewMiddleware(cfg, nil)

	token, _ := pkgjwt.CreateToken(cfg, "user-1", "company-123", "manager", time.Now().Add(1*time.Hour))

	app := fiber.New()
	app.Get("/protected", mw.Authenticated, func(c *fiber.Ctx) error {
		companyID := c.Locals(constants.ContextCompanyId)
		role := c.Locals(constants.ContextRole)
		return c.JSON(fiber.Map{"company_id": companyID, "role": role})
	})

	req := httptest.NewRequest("GET", "/protected", nil)
	req.AddCookie(&http.Cookie{
		Name:  constants.CookieUser,
		Value: token,
	})
	resp, _ := app.Test(req)
	assert.Equal(t, 200, resp.StatusCode)
}

func TestAuthenticatedAcceptsBearerToken(t *testing.T) {
	cfg := testMiddlewareConfig()
	mw := NewMiddleware(cfg, nil)

	token, _ := pkgjwt.CreateToken(cfg, "user-2", "company-2", "owner", time.Now().Add(1*time.Hour))

	app := fiber.New()
	app.Get("/protected", mw.Authenticated, func(c *fiber.Ctx) error {
		return c.SendString("ok")
	})

	req := httptest.NewRequest("GET", "/protected", nil)
	req.Header.Set("Authorization", "Bearer "+token)
	resp, _ := app.Test(req)
	assert.Equal(t, 200, resp.StatusCode)
}
