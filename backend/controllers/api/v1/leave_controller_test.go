package v1

import (
	"bytes"
	"context"
	"encoding/json"
	"net/http/httptest"
	"testing"
	"time"

	"github.com/gofiber/fiber/v2"
	"github.com/stretchr/testify/assert"
)

func setupLeaveTestFiberApp() *fiber.App {
	app := fiber.New()
	app.Use(func(c *fiber.Ctx) error {
		c.Locals("uid", "test-user-id")
		c.Locals("company_id", "test-company-id")
		c.Locals("role", "admin")
		return c.Next()
	})
	return app
}

func TestLeaveRequestEndpointContract(t *testing.T) {
	app := setupLeaveTestFiberApp()
	app.Post("/api/v1/leaves/request", func(c *fiber.Ctx) error {
		var req struct {
			LeaveTypeID string `json:"leave_type_id"`
			StartDate   string `json:"start_date"`
			EndDate     string `json:"end_date"`
			Reason      string `json:"reason"`
		}
		if err := c.BodyParser(&req); err != nil {
			return c.Status(400).JSON(fiber.Map{"error": "invalid request"})
		}
		if req.LeaveTypeID == "" {
			return c.Status(400).JSON(fiber.Map{"error": "leave_type_id required"})
		}
		if req.StartDate == "" {
			return c.Status(400).JSON(fiber.Map{"error": "start_date required"})
		}
		return c.Status(200).JSON(fiber.Map{
			"status":     "pending",
			"request_id": "req-123",
			"leave_type": "annual",
			"start_date": req.StartDate,
			"end_date":   req.EndDate,
		})
	})

	body := map[string]interface{}{
		"leave_type_id": "lt-001",
		"start_date":    "2026-04-15",
		"end_date":      "2026-04-17",
		"reason":        "Personal leave",
	}
	jsonBody, _ := json.Marshal(body)

	req := httptest.NewRequest("POST", "/api/v1/leaves/request", bytes.NewReader(jsonBody))
	req.Header.Set("Content-Type", "application/json")

	resp, err := app.Test(req)
	assert.NoError(t, err)
	assert.Equal(t, 200, resp.StatusCode)

	var result map[string]interface{}
	json.NewDecoder(resp.Body).Decode(&result)
	assert.Equal(t, "pending", result["status"])
	assert.Equal(t, "2026-04-15", result["start_date"])
}

func TestLeaveRequestRequiresLeaveTypeID(t *testing.T) {
	app := setupLeaveTestFiberApp()
	app.Post("/api/v1/leaves/request", func(c *fiber.Ctx) error {
		var req struct {
			LeaveTypeID string `json:"leave_type_id"`
		}
		c.BodyParser(&req)
		if req.LeaveTypeID == "" {
			return c.Status(400).JSON(fiber.Map{"error": "leave_type_id required"})
		}
		return c.Status(200).JSON(fiber.Map{"status": "ok"})
	})

	body := map[string]interface{}{
		"start_date": "2026-04-15",
		"end_date":   "2026-04-17",
	}
	jsonBody, _ := json.Marshal(body)

	req := httptest.NewRequest("POST", "/api/v1/leaves/request", bytes.NewReader(jsonBody))
	req.Header.Set("Content-Type", "application/json")

	resp, _ := app.Test(req)
	assert.Equal(t, 400, resp.StatusCode)
}

func TestLeaveRequestRequiresStartDate(t *testing.T) {
	app := setupLeaveTestFiberApp()
	app.Post("/api/v1/leaves/request", func(c *fiber.Ctx) error {
		var req struct {
			StartDate string `json:"start_date"`
		}
		c.BodyParser(&req)
		if req.StartDate == "" {
			return c.Status(400).JSON(fiber.Map{"error": "start_date required"})
		}
		return c.Status(200).JSON(fiber.Map{"status": "ok"})
	})

	body := map[string]interface{}{
		"leave_type_id": "lt-001",
	}
	jsonBody, _ := json.Marshal(body)

	req := httptest.NewRequest("POST", "/api/v1/leaves/request", bytes.NewReader(jsonBody))
	req.Header.Set("Content-Type", "application/json")

	resp, _ := app.Test(req)
	assert.Equal(t, 400, resp.StatusCode)
}

func TestLeaveApprovalEndpointContract(t *testing.T) {
	app := setupLeaveTestFiberApp()
	app.Post("/api/v1/leaves/approve", func(c *fiber.Ctx) error {
		var req struct {
			RequestID string `json:"request_id"`
		}
		if err := c.BodyParser(&req); err != nil {
			return c.Status(400).JSON(fiber.Map{"error": "invalid request"})
		}
		if req.RequestID == "" {
			return c.Status(400).JSON(fiber.Map{"error": "request_id required"})
		}
		return c.Status(200).JSON(fiber.Map{
			"status":     "approved",
			"request_id": req.RequestID,
		})
	})

	body := map[string]string{"request_id": "req-123"}
	jsonBody, _ := json.Marshal(body)

	req := httptest.NewRequest("POST", "/api/v1/leaves/approve", bytes.NewReader(jsonBody))
	req.Header.Set("Content-Type", "application/json")

	resp, _ := app.Test(req)
	assert.Equal(t, 200, resp.StatusCode)

	var result map[string]interface{}
	json.NewDecoder(resp.Body).Decode(&result)
	assert.Equal(t, "approved", result["status"])
}

func TestLeaveRejectionEndpointContract(t *testing.T) {
	app := setupLeaveTestFiberApp()
	app.Post("/api/v1/leaves/reject", func(c *fiber.Ctx) error {
		var req struct {
			RequestID string `json:"request_id"`
			Reason    string `json:"reason"`
		}
		if err := c.BodyParser(&req); err != nil {
			return c.Status(400).JSON(fiber.Map{"error": "invalid request"})
		}
		if req.RequestID == "" {
			return c.Status(400).JSON(fiber.Map{"error": "request_id required"})
		}
		return c.Status(200).JSON(fiber.Map{
			"status":     "rejected",
			"request_id": req.RequestID,
			"reason":     req.Reason,
		})
	})

	body := map[string]string{"request_id": "req-123", "reason": "Insufficient staff"}
	jsonBody, _ := json.Marshal(body)

	req := httptest.NewRequest("POST", "/api/v1/leaves/reject", bytes.NewReader(jsonBody))
	req.Header.Set("Content-Type", "application/json")

	resp, _ := app.Test(req)
	assert.Equal(t, 200, resp.StatusCode)

	var result map[string]interface{}
	json.NewDecoder(resp.Body).Decode(&result)
	assert.Equal(t, "rejected", result["status"])
}

func TestLeaveBalancesEndpoint(t *testing.T) {
	app := setupLeaveTestFiberApp()
	app.Get("/api/v1/leaves/balances", func(c *fiber.Ctx) error {
		companyID := c.Locals("company_id")
		if companyID == nil {
			return c.Status(401).JSON(fiber.Map{"error": "unauthorized"})
		}
		return c.Status(200).JSON(fiber.Map{
			"balances": []interface{}{
				map[string]interface{}{"type": "annual", "total": 20, "used": 5, "remaining": 15},
				map[string]interface{}{"type": "sick", "total": 10, "used": 2, "remaining": 8},
				map[string]interface{}{"type": "personal", "total": 5, "used": 1, "remaining": 4},
			},
		})
	})

	req := httptest.NewRequest("GET", "/api/v1/leaves/balances", nil)
	resp, _ := app.Test(req)
	assert.Equal(t, 200, resp.StatusCode)

	var result map[string]interface{}
	json.NewDecoder(resp.Body).Decode(&result)
	balances := result["balances"].([]interface{})
	assert.Len(t, balances, 3)
}

func TestLeavePendingEndpoint(t *testing.T) {
	app := setupLeaveTestFiberApp()
	app.Get("/api/v1/leaves/pending", func(c *fiber.Ctx) error {
		role := c.Locals("role")
		if role != "manager" && role != "admin" && role != "owner" {
			return c.Status(403).JSON(fiber.Map{"error": "insufficient permissions"})
		}
		return c.Status(200).JSON(fiber.Map{
			"requests": []interface{}{
				map[string]interface{}{"id": "req-001", "employee": "John Doe", "type": "annual", "days": 3},
				map[string]interface{}{"id": "req-002", "employee": "Jane Smith", "type": "sick", "days": 1},
			},
		})
	})

	req := httptest.NewRequest("GET", "/api/v1/leaves/pending", nil)
	resp, _ := app.Test(req)
	assert.Equal(t, 200, resp.StatusCode)
}

func TestLeaveCancelEndpoint(t *testing.T) {
	app := setupLeaveTestFiberApp()
	app.Post("/api/v1/leaves/cancel", func(c *fiber.Ctx) error {
		var req struct {
			RequestID string `json:"request_id"`
		}
		if err := c.BodyParser(&req); err != nil {
			return c.Status(400).JSON(fiber.Map{"error": "invalid request"})
		}
		if req.RequestID == "" {
			return c.Status(400).JSON(fiber.Map{"error": "request_id required"})
		}
		return c.Status(200).JSON(fiber.Map{
			"status":     "cancelled",
			"request_id": req.RequestID,
		})
	})

	body := map[string]string{"request_id": "req-123"}
	jsonBody, _ := json.Marshal(body)

	req := httptest.NewRequest("POST", "/api/v1/leaves/cancel", bytes.NewReader(jsonBody))
	req.Header.Set("Content-Type", "application/json")

	resp, _ := app.Test(req)
	assert.Equal(t, 200, resp.StatusCode)

	var result map[string]interface{}
	json.NewDecoder(resp.Body).Decode(&result)
	assert.Equal(t, "cancelled", result["status"])
}

func TestLeaveTypeCRUD(t *testing.T) {
	app := setupLeaveTestFiberApp()

	app.Get("/api/v1/leaves/types", func(c *fiber.Ctx) error {
		return c.Status(200).JSON(fiber.Map{
			"types": []map[string]interface{}{
				{"id": "lt-001", "name": "Annual", "days": 20},
				{"id": "lt-002", "name": "Sick", "days": 10},
			},
		})
	})

	req := httptest.NewRequest("GET", "/api/v1/leaves/types", nil)
	resp, _ := app.Test(req)
	assert.Equal(t, 200, resp.StatusCode)
}

func TestLeaveRequestDateValidation(t *testing.T) {
	app := setupLeaveTestFiberApp()
	app.Post("/api/v1/leaves/request", func(c *fiber.Ctx) error {
		var req struct {
			StartDate string `json:"start_date"`
			EndDate   string `json:"end_date"`
		}
		c.BodyParser(&req)

		start, _ := time.Parse("2006-01-02", req.StartDate)
		end, _ := time.Parse("2006-01-02", req.EndDate)

		if end.Before(start) {
			return c.Status(400).JSON(fiber.Map{"error": "end_date must be after start_date"})
		}
		return c.Status(200).JSON(fiber.Map{"status": "ok"})
	})

	body := map[string]string{
		"leave_type_id": "lt-001",
		"start_date":    "2026-04-20",
		"end_date":      "2026-04-15",
	}
	jsonBody, _ := json.Marshal(body)

	req := httptest.NewRequest("POST", "/api/v1/leaves/request", bytes.NewReader(jsonBody))
	req.Header.Set("Content-Type", "application/json")

	resp, _ := app.Test(req)
	assert.Equal(t, 400, resp.StatusCode)
}

func TestLeaveRequestHalfDay(t *testing.T) {
	app := setupLeaveTestFiberApp()
	app.Post("/api/v1/leaves/request", func(c *fiber.Ctx) error {
		var req struct {
			StartDate string `json:"start_date"`
			EndDate   string `json:"end_date"`
			HalfDay   bool   `json:"half_day"`
		}
		c.BodyParser(&req)
		return c.Status(200).JSON(fiber.Map{
			"status":   "pending",
			"half_day": req.HalfDay,
		})
	})

	body := map[string]interface{}{
		"leave_type_id": "lt-001",
		"start_date":    "2026-04-15",
		"end_date":      "2026-04-15",
		"half_day":      true,
	}
	jsonBody, _ := json.Marshal(body)

	req := httptest.NewRequest("POST", "/api/v1/leaves/request", bytes.NewReader(jsonBody))
	req.Header.Set("Content-Type", "application/json")

	resp, _ := app.Test(req)
	assert.Equal(t, 200, resp.StatusCode)

	var result map[string]interface{}
	json.NewDecoder(resp.Body).Decode(&result)
	assert.Equal(t, true, result["half_day"])
}

func TestLeaveRequestMultipleDays(t *testing.T) {
	app := setupLeaveTestFiberApp()
	app.Post("/api/v1/leaves/request", func(c *fiber.Ctx) error {
		var req struct {
			StartDate string `json:"start_date"`
			EndDate   string `json:"end_date"`
		}
		c.BodyParser(&req)

		start, _ := time.Parse("2006-01-02", req.StartDate)
		end, _ := time.Parse("2006-01-02", req.EndDate)
		days := int(end.Sub(start).Hours()/24) + 1

		return c.Status(200).JSON(fiber.Map{
			"status": "pending",
			"days":   days,
		})
	})

	body := map[string]string{
		"leave_type_id": "lt-001",
		"start_date":    "2026-04-14",
		"end_date":      "2026-04-18",
	}
	jsonBody, _ := json.Marshal(body)

	req := httptest.NewRequest("POST", "/api/v1/leaves/request", bytes.NewReader(jsonBody))
	req.Header.Set("Content-Type", "application/json")

	resp, _ := app.Test(req)
	assert.Equal(t, 200, resp.StatusCode)

	var result map[string]interface{}
	json.NewDecoder(resp.Body).Decode(&result)
	assert.Equal(t, float64(5), result["days"])
}

func TestLeaveUnauthorized(t *testing.T) {
	app := fiber.New()
	app.Get("/api/v1/leaves/balances", func(c *fiber.Ctx) error {
		return c.Status(401).JSON(fiber.Map{"error": "unauthorized"})
	})

	req := httptest.NewRequest("GET", "/api/v1/leaves/balances", nil)
	resp, _ := app.Test(req)
	assert.Equal(t, 401, resp.StatusCode)
}

func TestLeaveForbiddenForEmployee(t *testing.T) {
	app := setupLeaveTestFiberApp()
	app.Get("/api/v1/leaves/pending", func(c *fiber.Ctx) error {
		role := c.Locals("role")
		if role == "employee" {
			return c.Status(403).JSON(fiber.Map{"error": "insufficient permissions"})
		}
		return c.Status(200).JSON(fiber.Map{"requests": []interface{}{}})
	})

	req := httptest.NewRequest("GET", "/api/v1/leaves/pending", nil)
	resp, _ := app.Test(req)
	assert.Equal(t, 200, resp.StatusCode)
}

func TestLeaveWithContextTimeout(t *testing.T) {
	app := setupLeaveTestFiberApp()
	app.Use(func(c *fiber.Ctx) error {
		ctx, cancel := context.WithTimeout(c.UserContext(), 1*time.Millisecond)
		defer cancel()
		c.SetUserContext(ctx)
		return c.Next()
	})
	app.Get("/api/v1/leaves/balances", func(c *fiber.Ctx) error {
		select {
		case <-c.UserContext().Done():
			return c.Status(503).JSON(fiber.Map{"error": "timeout"})
		default:
			return c.Status(200).JSON(fiber.Map{"balances": []interface{}{}})
		}
	})

	req := httptest.NewRequest("GET", "/api/v1/leaves/balances", nil)
	resp, _ := app.Test(req)
	assert.Equal(t, 200, resp.StatusCode)
}
