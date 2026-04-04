package v1

import (
	"bytes"
	"encoding/json"
	"net/http/httptest"
	"testing"

	"github.com/gofiber/fiber/v2"
	"github.com/stretchr/testify/assert"
)

func TestPunchInEndpointContract(t *testing.T) {
	app := setupTestFiberApp()
	app.Post("/api/v1/attendance/punch-in", func(c *fiber.Ctx) error {
		var req struct {
			EmployeeID string `json:"employee_id"`
		}
		if err := c.BodyParser(&req); err != nil {
			return c.Status(400).JSON(fiber.Map{"error": "invalid request"})
		}
		if req.EmployeeID == "" {
			return c.Status(400).JSON(fiber.Map{"error": "employee_id required"})
		}
		return c.Status(200).JSON(fiber.Map{
			"status":   "punched_in",
			"event_id": "test-event-id",
		})
	})

	body := map[string]string{"employee_id": "emp-001"}
	jsonBody, _ := json.Marshal(body)

	req := httptest.NewRequest("POST", "/api/v1/attendance/punch-in", bytes.NewReader(jsonBody))
	req.Header.Set("Content-Type", "application/json")

	resp, err := app.Test(req)
	assert.NoError(t, err)
	assert.Equal(t, 200, resp.StatusCode)

	var result map[string]interface{}
	json.NewDecoder(resp.Body).Decode(&result)
	assert.Equal(t, "punched_in", result["status"])
}

func TestPunchInRequiresEmployeeID(t *testing.T) {
	app := setupTestFiberApp()
	app.Post("/api/v1/attendance/punch-in", func(c *fiber.Ctx) error {
		var req struct {
			EmployeeID string `json:"employee_id"`
		}
		c.BodyParser(&req)
		if req.EmployeeID == "" {
			return c.Status(400).JSON(fiber.Map{"error": "employee_id required"})
		}
		return c.Status(200).JSON(fiber.Map{"status": "ok"})
	})

	body := map[string]string{}
	jsonBody, _ := json.Marshal(body)

	req := httptest.NewRequest("POST", "/api/v1/attendance/punch-in", bytes.NewReader(jsonBody))
	req.Header.Set("Content-Type", "application/json")

	resp, _ := app.Test(req)
	assert.Equal(t, 400, resp.StatusCode)
}

func TestPunchOutEndpointContract(t *testing.T) {
	app := setupTestFiberApp()
	app.Post("/api/v1/attendance/punch-out", func(c *fiber.Ctx) error {
		var req struct {
			EmployeeID string `json:"employee_id"`
		}
		c.BodyParser(&req)
		if req.EmployeeID == "" {
			return c.Status(400).JSON(fiber.Map{"error": "employee_id required"})
		}
		return c.Status(200).JSON(fiber.Map{
			"status":   "punched_out",
			"event_id": "test-event-id",
		})
	})

	body := map[string]string{"employee_id": "emp-001"}
	jsonBody, _ := json.Marshal(body)

	req := httptest.NewRequest("POST", "/api/v1/attendance/punch-out", bytes.NewReader(jsonBody))
	req.Header.Set("Content-Type", "application/json")

	resp, _ := app.Test(req)
	assert.Equal(t, 200, resp.StatusCode)

	var result map[string]interface{}
	json.NewDecoder(resp.Body).Decode(&result)
	assert.Equal(t, "punched_out", result["status"])
}
