package utils

import (
	"encoding/json"
	"net/http/httptest"
	"testing"

	"github.com/gofiber/fiber/v2"
	"github.com/stretchr/testify/assert"
)

func setupFiberApp() *fiber.App {
	return fiber.New()
}

func TestJSONSuccess(t *testing.T) {
	app := setupFiberApp()
	app.Get("/test", func(c *fiber.Ctx) error {
		return JSONSuccess(c, 200, map[string]string{"key": "value"})
	})

	req := httptest.NewRequest("GET", "/test", nil)
	resp, err := app.Test(req)
	assert.NoError(t, err)
	assert.Equal(t, 200, resp.StatusCode)

	var body map[string]interface{}
	json.NewDecoder(resp.Body).Decode(&body)
	assert.Equal(t, "success", body["status"])
	data := body["data"].(map[string]interface{})
	assert.Equal(t, "value", data["key"])
}

func TestJSONFail(t *testing.T) {
	app := setupFiberApp()
	app.Get("/test", func(c *fiber.Ctx) error {
		return JSONFail(c, 400, "bad request")
	})

	req := httptest.NewRequest("GET", "/test", nil)
	resp, err := app.Test(req)
	assert.NoError(t, err)
	assert.Equal(t, 400, resp.StatusCode)

	var body map[string]interface{}
	json.NewDecoder(resp.Body).Decode(&body)
	assert.Equal(t, "fail", body["status"])
}

func TestJSONError(t *testing.T) {
	app := setupFiberApp()
	app.Get("/test", func(c *fiber.Ctx) error {
		return JSONError(c, 500, "internal error")
	})

	req := httptest.NewRequest("GET", "/test", nil)
	resp, err := app.Test(req)
	assert.NoError(t, err)
	assert.Equal(t, 500, resp.StatusCode)

	var body map[string]interface{}
	json.NewDecoder(resp.Body).Decode(&body)
	assert.Equal(t, "error", body["status"])
}
