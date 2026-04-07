package v1

import (
	"bytes"
	"encoding/json"
	"net/http/httptest"
	"testing"

	"github.com/gofiber/fiber/v2"
	"github.com/stretchr/testify/assert"
)

func setupTaskTestFiberApp() *fiber.App {
	app := fiber.New()
	app.Use(func(c *fiber.Ctx) error {
		c.Locals("uid", "test-user-id")
		c.Locals("company_id", "test-company-id")
		c.Locals("role", "employee")
		return c.Next()
	})
	return app
}

func TestTaskCreateEndpointContract(t *testing.T) {
	app := setupTaskTestFiberApp()
	app.Post("/api/v1/tasks", func(c *fiber.Ctx) error {
		var req struct {
			Title       string `json:"title"`
			Description string `json:"description"`
			Priority    string `json:"priority"`
			Deadline    string `json:"deadline"`
		}
		if err := c.BodyParser(&req); err != nil {
			return c.Status(400).JSON(fiber.Map{"error": "invalid request"})
		}
		if req.Title == "" {
			return c.Status(400).JSON(fiber.Map{"error": "title required"})
		}
		return c.Status(201).JSON(fiber.Map{
			"id":          "task-123",
			"title":       req.Title,
			"description": req.Description,
			"status":      "pending",
		})
	})

	body := map[string]interface{}{
		"title":       "Complete project report",
		"description": "Finish the quarterly report",
		"priority":    "high",
		"deadline":    "2026-04-20",
	}
	jsonBody, _ := json.Marshal(body)

	req := httptest.NewRequest("POST", "/api/v1/tasks", bytes.NewReader(jsonBody))
	req.Header.Set("Content-Type", "application/json")

	resp, err := app.Test(req)
	assert.NoError(t, err)
	assert.Equal(t, 201, resp.StatusCode)

	var result map[string]interface{}
	json.NewDecoder(resp.Body).Decode(&result)
	assert.Equal(t, "Complete project report", result["title"])
	assert.Equal(t, "pending", result["status"])
}

func TestTaskCreateRequiresTitle(t *testing.T) {
	app := setupTaskTestFiberApp()
	app.Post("/api/v1/tasks", func(c *fiber.Ctx) error {
		var req struct {
			Title string `json:"title"`
		}
		c.BodyParser(&req)
		if req.Title == "" {
			return c.Status(400).JSON(fiber.Map{"error": "title required"})
		}
		return c.Status(201).JSON(fiber.Map{"status": "ok"})
	})

	body := map[string]interface{}{
		"description": "Some description",
		"priority":    "low",
	}
	jsonBody, _ := json.Marshal(body)

	req := httptest.NewRequest("POST", "/api/v1/tasks", bytes.NewReader(jsonBody))
	req.Header.Set("Content-Type", "application/json")

	resp, _ := app.Test(req)
	assert.Equal(t, 400, resp.StatusCode)
}

func TestTaskListMyTasks(t *testing.T) {
	app := setupTaskTestFiberApp()
	app.Get("/api/v1/tasks/my", func(c *fiber.Ctx) error {
		uid := c.Locals("uid")
		if uid == nil {
			return c.Status(401).JSON(fiber.Map{"error": "unauthorized"})
		}
		return c.Status(200).JSON(fiber.Map{
			"tasks": []interface{}{
				map[string]interface{}{"id": "task-1", "title": "Task 1", "status": "in_progress"},
				map[string]interface{}{"id": "task-2", "title": "Task 2", "status": "pending"},
			},
		})
	})

	req := httptest.NewRequest("GET", "/api/v1/tasks/my", nil)
	resp, _ := app.Test(req)
	assert.Equal(t, 200, resp.StatusCode)

	var result map[string]interface{}
	json.NewDecoder(resp.Body).Decode(&result)
	tasks := result["tasks"].([]interface{})
	assert.Len(t, tasks, 2)
}

func TestTaskListTeamTasks(t *testing.T) {
	app := setupTaskTestFiberApp()
	app.Use(func(c *fiber.Ctx) error {
		c.Locals("role", "manager")
		return c.Next()
	})
	app.Get("/api/v1/tasks/team", func(c *fiber.Ctx) error {
		role := c.Locals("role")
		if role != "manager" && role != "admin" && role != "owner" {
			return c.Status(403).JSON(fiber.Map{"error": "insufficient permissions"})
		}
		return c.Status(200).JSON(fiber.Map{
			"tasks": []interface{}{
				map[string]interface{}{"id": "task-1", "title": "Team Task 1", "assignee": "John"},
				map[string]interface{}{"id": "task-2", "title": "Team Task 2", "assignee": "Jane"},
			},
		})
	})

	req := httptest.NewRequest("GET", "/api/v1/tasks/team", nil)
	resp, _ := app.Test(req)
	assert.Equal(t, 200, resp.StatusCode)
}

func TestTaskListTeamTasksForbiddenForEmployee(t *testing.T) {
	app := setupTaskTestFiberApp()
	app.Get("/api/v1/tasks/team", func(c *fiber.Ctx) error {
		role := c.Locals("role")
		if role == "employee" {
			return c.Status(403).JSON(fiber.Map{"error": "insufficient permissions"})
		}
		return c.Status(200).JSON(fiber.Map{"tasks": []interface{}{}})
	})

	req := httptest.NewRequest("GET", "/api/v1/tasks/team", nil)
	resp, _ := app.Test(req)
	assert.Equal(t, 403, resp.StatusCode, "Employee should get 403 for team tasks")
}

func TestTaskGetByID(t *testing.T) {
	app := setupTaskTestFiberApp()
	app.Get("/api/v1/tasks/:id", func(c *fiber.Ctx) error {
		taskID := c.Params("id")
		if taskID == "" {
			return c.Status(400).JSON(fiber.Map{"error": "task id required"})
		}
		return c.Status(200).JSON(fiber.Map{
			"id":          taskID,
			"title":       "Test Task",
			"description": "Test Description",
			"status":      "in_progress",
		})
	})

	req := httptest.NewRequest("GET", "/api/v1/tasks/task-123", nil)
	resp, _ := app.Test(req)
	assert.Equal(t, 200, resp.StatusCode)

	var result map[string]interface{}
	json.NewDecoder(resp.Body).Decode(&result)
	assert.Equal(t, "task-123", result["id"])
}

func TestTaskUpdateStatus(t *testing.T) {
	app := setupTaskTestFiberApp()
	app.Patch("/api/v1/tasks/:id/status", func(c *fiber.Ctx) error {
		taskID := c.Params("id")
		var req struct {
			Status string `json:"status"`
		}
		if err := c.BodyParser(&req); err != nil {
			return c.Status(400).JSON(fiber.Map{"error": "invalid request"})
		}
		validStatuses := map[string]bool{"pending": true, "in_progress": true, "completed": true, "cancelled": true}
		if !validStatuses[req.Status] {
			return c.Status(400).JSON(fiber.Map{"error": "invalid status"})
		}
		return c.Status(200).JSON(fiber.Map{
			"id":     taskID,
			"status": req.Status,
		})
	})

	body := map[string]string{"status": "completed"}
	jsonBody, _ := json.Marshal(body)

	req := httptest.NewRequest("PATCH", "/api/v1/tasks/task-123/status", bytes.NewReader(jsonBody))
	req.Header.Set("Content-Type", "application/json")

	resp, _ := app.Test(req)
	assert.Equal(t, 200, resp.StatusCode)

	var result map[string]interface{}
	json.NewDecoder(resp.Body).Decode(&result)
	assert.Equal(t, "completed", result["status"])
}

func TestTaskUpdateStatusInvalidStatus(t *testing.T) {
	app := setupTaskTestFiberApp()
	app.Patch("/api/v1/tasks/:id/status", func(c *fiber.Ctx) error {
		var req struct {
			Status string `json:"status"`
		}
		c.BodyParser(&req)
		validStatuses := map[string]bool{"pending": true, "in_progress": true, "completed": true}
		if !validStatuses[req.Status] {
			return c.Status(400).JSON(fiber.Map{"error": "invalid status"})
		}
		return c.Status(200).JSON(fiber.Map{"status": "ok"})
	})

	body := map[string]string{"status": "invalid_status"}
	jsonBody, _ := json.Marshal(body)

	req := httptest.NewRequest("PATCH", "/api/v1/tasks/task-123/status", bytes.NewReader(jsonBody))
	req.Header.Set("Content-Type", "application/json")

	resp, _ := app.Test(req)
	assert.Equal(t, 400, resp.StatusCode)
}

func TestTaskUpdate(t *testing.T) {
	app := setupTaskTestFiberApp()
	app.Patch("/api/v1/tasks/:id", func(c *fiber.Ctx) error {
		taskID := c.Params("id")
		var req struct {
			Title       string `json:"title"`
			Description string `json:"description"`
			Priority    string `json:"priority"`
		}
		c.BodyParser(&req)
		return c.Status(200).JSON(fiber.Map{
			"id":          taskID,
			"title":       req.Title,
			"description": req.Description,
			"priority":    req.Priority,
		})
	})

	body := map[string]interface{}{
		"title":       "Updated Title",
		"description": "Updated Description",
		"priority":    "low",
	}
	jsonBody, _ := json.Marshal(body)

	req := httptest.NewRequest("PATCH", "/api/v1/tasks/task-123", bytes.NewReader(jsonBody))
	req.Header.Set("Content-Type", "application/json")

	resp, _ := app.Test(req)
	assert.Equal(t, 200, resp.StatusCode)

	var result map[string]interface{}
	json.NewDecoder(resp.Body).Decode(&result)
	assert.Equal(t, "Updated Title", result["title"])
}

func TestTaskDelete(t *testing.T) {
	app := setupTaskTestFiberApp()
	app.Delete("/api/v1/tasks/:id", func(c *fiber.Ctx) error {
		taskID := c.Params("id")
		if taskID == "" {
			return c.Status(400).JSON(fiber.Map{"error": "task id required"})
		}
		return c.Status(200).JSON(fiber.Map{
			"status": "deleted",
			"id":     taskID,
		})
	})

	req := httptest.NewRequest("DELETE", "/api/v1/tasks/task-123", nil)
	resp, _ := app.Test(req)
	assert.Equal(t, 200, resp.StatusCode)

	var result map[string]interface{}
	json.NewDecoder(resp.Body).Decode(&result)
	assert.Equal(t, "deleted", result["status"])
}

func TestTaskLogTime(t *testing.T) {
	app := setupTaskTestFiberApp()
	app.Post("/api/v1/tasks/:id/time", func(c *fiber.Ctx) error {
		taskID := c.Params("id")
		var req struct {
			Hours float64 `json:"hours"`
			Note  string  `json:"note"`
		}
		if err := c.BodyParser(&req); err != nil {
			return c.Status(400).JSON(fiber.Map{"error": "invalid request"})
		}
		if req.Hours <= 0 {
			return c.Status(400).JSON(fiber.Map{"error": "hours must be positive"})
		}
		return c.Status(200).JSON(fiber.Map{
			"id":    taskID,
			"hours": req.Hours,
			"note":  req.Note,
		})
	})

	body := map[string]interface{}{
		"hours": 2.5,
		"note":  "Worked on feature implementation",
	}
	jsonBody, _ := json.Marshal(body)

	req := httptest.NewRequest("POST", "/api/v1/tasks/task-123/time", bytes.NewReader(jsonBody))
	req.Header.Set("Content-Type", "application/json")

	resp, _ := app.Test(req)
	assert.Equal(t, 200, resp.StatusCode)

	var result map[string]interface{}
	json.NewDecoder(resp.Body).Decode(&result)
	assert.Equal(t, 2.5, result["hours"])
}

func TestTaskLogTimeInvalidHours(t *testing.T) {
	app := setupTaskTestFiberApp()
	app.Post("/api/v1/tasks/:id/time", func(c *fiber.Ctx) error {
		var req struct {
			Hours float64 `json:"hours"`
		}
		c.BodyParser(&req)
		if req.Hours <= 0 {
			return c.Status(400).JSON(fiber.Map{"error": "hours must be positive"})
		}
		return c.Status(200).JSON(fiber.Map{"status": "ok"})
	})

	body := map[string]interface{}{"hours": -1.0}
	jsonBody, _ := json.Marshal(body)

	req := httptest.NewRequest("POST", "/api/v1/tasks/task-123/time", bytes.NewReader(jsonBody))
	req.Header.Set("Content-Type", "application/json")

	resp, _ := app.Test(req)
	assert.Equal(t, 400, resp.StatusCode)
}

func TestTaskPriorityLevels(t *testing.T) {
	app := setupTaskTestFiberApp()
	app.Post("/api/v1/tasks", func(c *fiber.Ctx) error {
		var req struct {
			Priority string `json:"priority"`
		}
		c.BodyParser(&req)
		validPriorities := map[string]bool{"low": true, "medium": true, "high": true, "urgent": true}
		if req.Priority != "" && !validPriorities[req.Priority] {
			return c.Status(400).JSON(fiber.Map{"error": "invalid priority"})
		}
		return c.Status(201).JSON(fiber.Map{"priority": req.Priority})
	})

	testCases := []struct {
		name     string
		priority string
		wantCode int
	}{
		{"low priority", "low", 201},
		{"medium priority", "medium", 201},
		{"high priority", "high", 201},
		{"urgent priority", "urgent", 201},
		{"invalid priority", "critical", 400},
	}

	for _, tc := range testCases {
		t.Run(tc.name, func(t *testing.T) {
			body := map[string]string{"title": "Test", "priority": tc.priority}
			jsonBody, _ := json.Marshal(body)

			req := httptest.NewRequest("POST", "/api/v1/tasks", bytes.NewReader(jsonBody))
			req.Header.Set("Content-Type", "application/json")

			resp, _ := app.Test(req)
			assert.Equal(t, tc.wantCode, resp.StatusCode)
		})
	}
}

func TestTaskWithAssignee(t *testing.T) {
	app := setupTaskTestFiberApp()
	app.Post("/api/v1/tasks", func(c *fiber.Ctx) error {
		var req struct {
			Title      string `json:"title"`
			AssigneeID string `json:"assignee_id"`
		}
		c.BodyParser(&req)
		return c.Status(201).JSON(fiber.Map{
			"title":       req.Title,
			"assignee_id": req.AssigneeID,
		})
	})

	body := map[string]interface{}{
		"title":       "Review code",
		"assignee_id": "emp-456",
	}
	jsonBody, _ := json.Marshal(body)

	req := httptest.NewRequest("POST", "/api/v1/tasks", bytes.NewReader(jsonBody))
	req.Header.Set("Content-Type", "application/json")

	resp, _ := app.Test(req)
	assert.Equal(t, 201, resp.StatusCode)

	var result map[string]interface{}
	json.NewDecoder(resp.Body).Decode(&result)
	assert.Equal(t, "emp-456", result["assignee_id"])
}

func TestTaskWithProject(t *testing.T) {
	app := setupTaskTestFiberApp()
	app.Post("/api/v1/tasks", func(c *fiber.Ctx) error {
		var req struct {
			Title     string `json:"title"`
			ProjectID string `json:"project_id"`
		}
		c.BodyParser(&req)
		return c.Status(201).JSON(fiber.Map{
			"title":      req.Title,
			"project_id": req.ProjectID,
		})
	})

	body := map[string]interface{}{
		"title":      "Project task",
		"project_id": "proj-789",
	}
	jsonBody, _ := json.Marshal(body)

	req := httptest.NewRequest("POST", "/api/v1/tasks", bytes.NewReader(jsonBody))
	req.Header.Set("Content-Type", "application/json")

	resp, _ := app.Test(req)
	assert.Equal(t, 201, resp.StatusCode)

	var result map[string]interface{}
	json.NewDecoder(resp.Body).Decode(&result)
	assert.Equal(t, "proj-789", result["project_id"])
}
