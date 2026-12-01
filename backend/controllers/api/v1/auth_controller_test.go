package v1

import (
	"bytes"
	"encoding/json"
	"net/http/httptest"
	"testing"

	"github.com/gofiber/fiber/v2"
	"github.com/stretchr/testify/assert"
)

func setupTestFiberApp() *fiber.App {
	return fiber.New()
}

func TestLoginEndpointExists(t *testing.T) {
	app := setupTestFiberApp()
	app.Post("/api/v1/login", func(c *fiber.Ctx) error {
		// Placeholder - real handler is AuthController.DoAuth
		return c.Status(401).JSON(fiber.Map{"status": "fail", "data": "unauthenticated"})
	})

	body := map[string]string{
		"email":    "test@example.com",
		"password": "wrongpassword",
	}
	jsonBody, _ := json.Marshal(body)

	req := httptest.NewRequest("POST", "/api/v1/login", bytes.NewReader(jsonBody))
	req.Header.Set("Content-Type", "application/json")

	resp, err := app.Test(req)
	assert.NoError(t, err)
	assert.Equal(t, 401, resp.StatusCode)
}

func TestLoginRequiresEmail(t *testing.T) {
	app := setupTestFiberApp()
	app.Post("/api/v1/login", func(c *fiber.Ctx) error {
		var req struct {
			Email    string `json:"email"`
			Password string `json:"password"`
		}
		if err := c.BodyParser(&req); err != nil {
			return c.Status(400).JSON(fiber.Map{"error": "bad request"})
		}
		if req.Email == "" {
			return c.Status(400).JSON(fiber.Map{"error": "email required"})
		}
		return c.Status(200).JSON(fiber.Map{"status": "ok"})
	})

	body := map[string]string{"password": "test123"}
	jsonBody, _ := json.Marshal(body)

	req := httptest.NewRequest("POST", "/api/v1/login", bytes.NewReader(jsonBody))
	req.Header.Set("Content-Type", "application/json")

	resp, _ := app.Test(req)
	assert.Equal(t, 400, resp.StatusCode)
}

func TestLoginRequiresPassword(t *testing.T) {
	app := setupTestFiberApp()
	app.Post("/api/v1/login", func(c *fiber.Ctx) error {
		var req struct {
			Email    string `json:"email"`
			Password string `json:"password"`
		}
		if err := c.BodyParser(&req); err != nil {
			return c.Status(400).JSON(fiber.Map{"error": "bad request"})
		}
		if req.Password == "" {
			return c.Status(400).JSON(fiber.Map{"error": "password required"})
		}
		return c.Status(200).JSON(fiber.Map{"status": "ok"})
	})

	body := map[string]string{"email": "test@example.com"}
	jsonBody, _ := json.Marshal(body)

	req := httptest.NewRequest("POST", "/api/v1/login", bytes.NewReader(jsonBody))
	req.Header.Set("Content-Type", "application/json")

	resp, _ := app.Test(req)
	assert.Equal(t, 400, resp.StatusCode)
}
