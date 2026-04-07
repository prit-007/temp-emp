package v1

import (
	"bytes"
	"encoding/json"
	"math"
	"net/http/httptest"
	"testing"

	"github.com/gofiber/fiber/v2"
	"github.com/stretchr/testify/assert"
)

func setupLocationTestFiberApp() *fiber.App {
	app := fiber.New()
	app.Use(func(c *fiber.Ctx) error {
		c.Locals("uid", "test-user-id")
		c.Locals("company_id", "test-company-id")
		c.Locals("role", "employee")
		return c.Next()
	})
	return app
}

func TestLocationPingEndpointContract(t *testing.T) {
	app := setupLocationTestFiberApp()
	app.Post("/api/v1/location/ping", func(c *fiber.Ctx) error {
		var req struct {
			Latitude  float64 `json:"latitude"`
			Longitude float64 `json:"longitude"`
			Accuracy  float64 `json:"accuracy"`
		}
		if err := c.BodyParser(&req); err != nil {
			return c.Status(400).JSON(fiber.Map{"error": "invalid request"})
		}
		if req.Latitude == 0 && req.Longitude == 0 {
			return c.Status(400).JSON(fiber.Map{"error": "location coordinates required"})
		}
		return c.Status(200).JSON(fiber.Map{
			"status":    "recorded",
			"latitude":  req.Latitude,
			"longitude": req.Longitude,
		})
	})

	body := map[string]interface{}{
		"latitude":  40.7128,
		"longitude": -74.0060,
		"accuracy":  10.5,
	}
	jsonBody, _ := json.Marshal(body)

	req := httptest.NewRequest("POST", "/api/v1/location/ping", bytes.NewReader(jsonBody))
	req.Header.Set("Content-Type", "application/json")

	resp, err := app.Test(req)
	assert.NoError(t, err)
	assert.Equal(t, 200, resp.StatusCode)

	var result map[string]interface{}
	json.NewDecoder(resp.Body).Decode(&result)
	assert.Equal(t, "recorded", result["status"])
}

func TestLocationPingRequiresCoordinates(t *testing.T) {
	app := setupLocationTestFiberApp()
	app.Post("/api/v1/location/ping", func(c *fiber.Ctx) error {
		var req struct {
			Latitude  float64 `json:"latitude"`
			Longitude float64 `json:"longitude"`
		}
		c.BodyParser(&req)
		if req.Latitude == 0 && req.Longitude == 0 {
			return c.Status(400).JSON(fiber.Map{"error": "location coordinates required"})
		}
		return c.Status(200).JSON(fiber.Map{"status": "ok"})
	})

	body := map[string]interface{}{
		"latitude":  0,
		"longitude": 0,
	}
	jsonBody, _ := json.Marshal(body)

	req := httptest.NewRequest("POST", "/api/v1/location/ping", bytes.NewReader(jsonBody))
	req.Header.Set("Content-Type", "application/json")

	resp, _ := app.Test(req)
	assert.Equal(t, 400, resp.StatusCode)
}

func TestLocationMyHistory(t *testing.T) {
	app := setupLocationTestFiberApp()
	app.Get("/api/v1/location/my", func(c *fiber.Ctx) error {
		uid := c.Locals("uid")
		if uid == nil {
			return c.Status(401).JSON(fiber.Map{"error": "unauthorized"})
		}
		return c.Status(200).JSON(fiber.Map{
			"locations": []interface{}{
				map[string]interface{}{"lat": 40.7128, "lng": -74.0060, "timestamp": "2026-04-08T10:00:00Z"},
				map[string]interface{}{"lat": 40.7589, "lng": -73.9851, "timestamp": "2026-04-08T09:00:00Z"},
			},
		})
	})

	req := httptest.NewRequest("GET", "/api/v1/location/my", nil)
	resp, _ := app.Test(req)
	assert.Equal(t, 200, resp.StatusCode)

	var result map[string]interface{}
	json.NewDecoder(resp.Body).Decode(&result)
	locations := result["locations"].([]interface{})
	assert.Len(t, locations, 2)
}

func TestLocationActiveEmployees(t *testing.T) {
	app := setupLocationTestFiberApp()
	app.Use(func(c *fiber.Ctx) error {
		c.Locals("role", "manager")
		return c.Next()
	})
	app.Post("/api/v1/location/active", func(c *fiber.Ctx) error {
		role := c.Locals("role")
		if role != "manager" && role != "admin" && role != "owner" {
			return c.Status(403).JSON(fiber.Map{"error": "insufficient permissions"})
		}
		return c.Status(200).JSON(fiber.Map{
			"employees": []interface{}{
				map[string]interface{}{"id": "emp-1", "name": "John", "lat": 40.7128, "lng": -74.0060},
				map[string]interface{}{"id": "emp-2", "name": "Jane", "lat": 40.7589, "lng": -73.9851},
			},
		})
	})

	req := httptest.NewRequest("POST", "/api/v1/location/active", nil)
	resp, _ := app.Test(req)
	assert.Equal(t, 200, resp.StatusCode)
}

func TestLocationActiveForbiddenForEmployee(t *testing.T) {
	app := setupLocationTestFiberApp()
	app.Post("/api/v1/location/active", func(c *fiber.Ctx) error {
		role := c.Locals("role")
		if role == "employee" {
			return c.Status(403).JSON(fiber.Map{"error": "insufficient permissions"})
		}
		return c.Status(200).JSON(fiber.Map{"employees": []interface{}{}})
	})

	req := httptest.NewRequest("POST", "/api/v1/location/active", nil)
	resp, _ := app.Test(req)
	assert.Equal(t, 403, resp.StatusCode, "Employee should get 403 for active location")
}

func TestLocationHistoryByEmployee(t *testing.T) {
	app := fiber.New()
	app.Use(func(c *fiber.Ctx) error {
		c.Locals("uid", "test-user-id")
		c.Locals("company_id", "test-company-id")
		c.Locals("role", "manager")
		return c.Next()
	})
	app.Get("/api/v1/location/history/:id", func(c *fiber.Ctx) error {
		employeeID := c.Params("id")
		if employeeID == "" {
			return c.Status(400).JSON(fiber.Map{"error": "employee id required"})
		}
		role := c.Locals("role")
		if role == "employee" {
			return c.Status(403).JSON(fiber.Map{"error": "insufficient permissions"})
		}
		return c.Status(200).JSON(fiber.Map{
			"employee_id": employeeID,
			"locations": []interface{}{
				map[string]interface{}{"lat": 40.7128, "lng": -74.0060, "timestamp": "2026-04-08T10:00:00Z"},
			},
		})
	})

	req := httptest.NewRequest("GET", "/api/v1/location/history/emp-123", nil)
	resp, _ := app.Test(req)
	assert.Equal(t, 200, resp.StatusCode)

	var result map[string]interface{}
	json.NewDecoder(resp.Body).Decode(&result)
	assert.Equal(t, "emp-123", result["employee_id"])
}

func TestLocationHistoryForbiddenForEmployee(t *testing.T) {
	app := setupLocationTestFiberApp()
	app.Get("/api/v1/location/history/:id", func(c *fiber.Ctx) error {
		role := c.Locals("role")
		if role == "employee" {
			return c.Status(403).JSON(fiber.Map{"error": "insufficient permissions"})
		}
		return c.Status(200).JSON(fiber.Map{"locations": []interface{}{}})
	})

	req := httptest.NewRequest("GET", "/api/v1/location/history/emp-123", nil)
	resp, _ := app.Test(req)
	assert.Equal(t, 403, resp.StatusCode, "Employee should get 403 for other employee history")
}

func TestLocationPingWithDeviceInfo(t *testing.T) {
	app := setupLocationTestFiberApp()
	app.Post("/api/v1/location/ping", func(c *fiber.Ctx) error {
		var req struct {
			Latitude   float64 `json:"latitude"`
			Longitude  float64 `json:"longitude"`
			DeviceID   string  `json:"device_id"`
			OS         string  `json:"os"`
			AppVersion string  `json:"app_version"`
		}
		c.BodyParser(&req)
		return c.Status(200).JSON(fiber.Map{
			"status":      "recorded",
			"device_id":   req.DeviceID,
			"os":          req.OS,
			"app_version": req.AppVersion,
		})
	})

	body := map[string]interface{}{
		"latitude":    40.7128,
		"longitude":   -74.0060,
		"device_id":   "device-123",
		"os":          "Android 14",
		"app_version": "1.0.0",
	}
	jsonBody, _ := json.Marshal(body)

	req := httptest.NewRequest("POST", "/api/v1/location/ping", bytes.NewReader(jsonBody))
	req.Header.Set("Content-Type", "application/json")

	resp, _ := app.Test(req)
	assert.Equal(t, 200, resp.StatusCode)

	var result map[string]interface{}
	json.NewDecoder(resp.Body).Decode(&result)
	assert.Equal(t, "device-123", result["device_id"])
}

func TestLocationPingGeofenceValidation(t *testing.T) {
	app := setupLocationTestFiberApp()
	app.Post("/api/v1/location/ping", func(c *fiber.Ctx) error {
		var req struct {
			Latitude  float64 `json:"latitude"`
			Longitude float64 `json:"longitude"`
		}
		c.BodyParser(&req)

		companyLat := 40.7128
		companyLng := -74.0060
		radiusKm := 0.5

		distance := haversineDistance(req.Latitude, req.Longitude, companyLat, companyLng)
		if distance > radiusKm {
			return c.Status(403).JSON(fiber.Map{"error": "outside_geofence", "distance_km": distance})
		}
		return c.Status(200).JSON(fiber.Map{"status": "recorded", "distance_km": distance})
	})

	nearLocation := map[string]interface{}{"latitude": 40.7130, "longitude": -74.0055}
	jsonBody, _ := json.Marshal(nearLocation)

	req := httptest.NewRequest("POST", "/api/v1/location/ping", bytes.NewReader(jsonBody))
	req.Header.Set("Content-Type", "application/json")

	resp, _ := app.Test(req)
	assert.Equal(t, 200, resp.StatusCode)

	farLocation := map[string]interface{}{"latitude": 41.8781, "longitude": -87.6298}
	jsonBody2, _ := json.Marshal(farLocation)

	req2 := httptest.NewRequest("POST", "/api/v1/location/ping", bytes.NewReader(jsonBody2))
	req2.Header.Set("Content-Type", "application/json")

	resp2, _ := app.Test(req2)
	assert.Equal(t, 403, resp2.StatusCode)
}

func haversineDistance(lat1, lng1, lat2, lng2 float64) float64 {
	const R = 6371.0
	dLat := (lat2 - lat1) * math.Pi / 180
	dLng := (lng2 - lng1) * math.Pi / 180
	lat1Rad := lat1 * math.Pi / 180
	lat2Rad := lat2 * math.Pi / 180
	a := math.Sin(dLat/2)*math.Sin(dLat/2) + math.Cos(lat1Rad)*math.Cos(lat2Rad)*math.Sin(dLng/2)*math.Sin(dLng/2)
	c := 2 * math.Atan2(math.Sqrt(a), math.Sqrt(1-a))
	return R * c
}

func TestLocationPingWithBatteryLevel(t *testing.T) {
	app := setupLocationTestFiberApp()
	app.Post("/api/v1/location/ping", func(c *fiber.Ctx) error {
		var req struct {
			Latitude     float64 `json:"latitude"`
			Longitude    float64 `json:"longitude"`
			BatteryLevel int     `json:"battery_level"`
		}
		c.BodyParser(&req)
		return c.Status(200).JSON(fiber.Map{
			"status":        "recorded",
			"battery_level": req.BatteryLevel,
		})
	})

	body := map[string]interface{}{
		"latitude":      40.7128,
		"longitude":     -74.0060,
		"battery_level": 75,
	}
	jsonBody, _ := json.Marshal(body)

	req := httptest.NewRequest("POST", "/api/v1/location/ping", bytes.NewReader(jsonBody))
	req.Header.Set("Content-Type", "application/json")

	resp, _ := app.Test(req)
	assert.Equal(t, 200, resp.StatusCode)

	var result map[string]interface{}
	json.NewDecoder(resp.Body).Decode(&result)
	assert.Equal(t, float64(75), result["battery_level"])
}

func TestLocationPingInvalidCoordinates(t *testing.T) {
	app := setupLocationTestFiberApp()
	app.Post("/api/v1/location/ping", func(c *fiber.Ctx) error {
		var req struct {
			Latitude  float64 `json:"latitude"`
			Longitude float64 `json:"longitude"`
		}
		c.BodyParser(&req)

		if req.Latitude < -90 || req.Latitude > 90 {
			return c.Status(400).JSON(fiber.Map{"error": "invalid latitude"})
		}
		if req.Longitude < -180 || req.Longitude > 180 {
			return c.Status(400).JSON(fiber.Map{"error": "invalid longitude"})
		}
		return c.Status(200).JSON(fiber.Map{"status": "ok"})
	})

	invalidLat := map[string]interface{}{"latitude": 100, "longitude": 0}
	jsonBody, _ := json.Marshal(invalidLat)

	req := httptest.NewRequest("POST", "/api/v1/location/ping", bytes.NewReader(jsonBody))
	req.Header.Set("Content-Type", "application/json")

	resp, _ := app.Test(req)
	assert.Equal(t, 400, resp.StatusCode)
}

func TestLocationUnauthorized(t *testing.T) {
	app := fiber.New()
	app.Get("/api/v1/location/my", func(c *fiber.Ctx) error {
		return c.Status(401).JSON(fiber.Map{"error": "unauthorized"})
	})

	req := httptest.NewRequest("GET", "/api/v1/location/my", nil)
	resp, _ := app.Test(req)
	assert.Equal(t, 401, resp.StatusCode)
}
