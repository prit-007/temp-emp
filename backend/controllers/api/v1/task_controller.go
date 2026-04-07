package v1

import (
	"net/http"

	"github.com/doug-martin/goqu/v9"
	"github.com/gofiber/fiber/v2"
	"go.uber.org/zap"

	"github.com/employeepro/backend/constants"
	"github.com/employeepro/backend/models"
	"github.com/employeepro/backend/services"
	"github.com/employeepro/backend/utils"
)

type TaskController struct {
	taskService *services.TaskService
	logger      *zap.Logger
}

func NewTaskController(goqu *goqu.Database, logger *zap.Logger) (*TaskController, error) {
	taskModel, err := models.InitTaskModel(goqu)
	if err != nil {
		return nil, err
	}

	taskSvc := services.NewTaskService(&taskModel, goqu)

	return &TaskController{
		taskService: taskSvc,
		logger:      logger,
	}, nil
}

func (ctrl *TaskController) CreateTask(c *fiber.Ctx) error {
	var req struct {
		Title          string  `json:"title"`
		Description    string  `json:"description"`
		AssignedTo     string  `json:"assigned_to"`
		Priority       string  `json:"priority"`
		Deadline       string  `json:"deadline"`
		EstimatedHours float64 `json:"estimated_hours"`
		Category       string  `json:"category"`
	}

	if err := c.BodyParser(&req); err != nil {
		return utils.JSONFail(c, http.StatusBadRequest, "invalid request")
	}

	createdBy := c.Locals(constants.ContextUid).(string)
	companyID := c.Locals(constants.ContextCompanyId).(string)

	task := models.Task{
		Title:      req.Title,
		AssignedTo: req.AssignedTo,
		CreatedBy:  createdBy,
		Priority:   req.Priority,
	}
	if req.Description != "" {
		task.Description = &req.Description
	}
	if req.EstimatedHours > 0 {
		task.EstimatedHours = &req.EstimatedHours
	}
	if req.Category != "" {
		task.Category = &req.Category
	}

	if req.Deadline != "" {
		deadlineStr := req.Deadline
		task.Deadline = &deadlineStr
	}

	result, err := ctrl.taskService.CreateTask(c.Context(), task, companyID)
	if err != nil {
		ctrl.logger.Error("create task failed", zap.Error(err))
		return utils.JSONError(c, http.StatusBadRequest, err.Error())
	}

	return utils.JSONSuccess(c, http.StatusCreated, result)
}

func (ctrl *TaskController) GetTask(c *fiber.Ctx) error {
	taskID := c.Params("id")
	companyID := c.Locals(constants.ContextCompanyId).(string)

	task, err := ctrl.taskService.GetTaskByID(c.Context(), taskID, companyID)
	if err != nil {
		ctrl.logger.Error("get task failed", zap.Error(err))
		return utils.JSONError(c, http.StatusNotFound, "task not found")
	}

	return utils.JSONSuccess(c, http.StatusOK, task)
}

func (ctrl *TaskController) GetMyTasks(c *fiber.Ctx) error {
	employeeID := c.Locals(constants.ContextUid).(string)
	companyID := c.Locals(constants.ContextCompanyId).(string)

	tasks, err := ctrl.taskService.GetTasksByAssignee(c.Context(), employeeID, companyID)
	if err != nil {
		ctrl.logger.Error("get my tasks failed", zap.Error(err))
		return utils.JSONError(c, http.StatusInternalServerError, err.Error())
	}

	return utils.JSONSuccess(c, http.StatusOK, tasks)
}

func (ctrl *TaskController) GetTeamTasks(c *fiber.Ctx) error {
	var req struct {
		MemberIDs []string `json:"member_ids"`
	}

	if err := c.BodyParser(&req); err != nil {
		return utils.JSONFail(c, http.StatusBadRequest, "invalid request")
	}

	if len(req.MemberIDs) == 0 {
		return utils.JSONFail(c, http.StatusBadRequest, "member_ids required")
	}

	companyID := c.Locals(constants.ContextCompanyId).(string)

	tasks, err := ctrl.taskService.GetTasksByTeam(c.Context(), req.MemberIDs, companyID)
	if err != nil {
		ctrl.logger.Error("get team tasks failed", zap.Error(err))
		return utils.JSONError(c, http.StatusInternalServerError, err.Error())
	}

	return utils.JSONSuccess(c, http.StatusOK, tasks)
}

func (ctrl *TaskController) UpdateTaskStatus(c *fiber.Ctx) error {
	taskID := c.Params("id")
	companyID := c.Locals(constants.ContextCompanyId).(string)

	var req struct {
		Status string `json:"status"`
	}

	if err := c.BodyParser(&req); err != nil {
		return utils.JSONFail(c, http.StatusBadRequest, "invalid request")
	}

	err := ctrl.taskService.UpdateTaskStatus(c.Context(), taskID, req.Status, companyID)
	if err != nil {
		ctrl.logger.Error("update task status failed", zap.Error(err))
		return utils.JSONError(c, http.StatusBadRequest, err.Error())
	}

	return utils.JSONSuccess(c, http.StatusOK, map[string]string{"status": "updated"})
}

func (ctrl *TaskController) UpdateTask(c *fiber.Ctx) error {
	taskID := c.Params("id")
	companyID := c.Locals(constants.ContextCompanyId).(string)

	var req map[string]interface{}
	if err := c.BodyParser(&req); err != nil {
		return utils.JSONFail(c, http.StatusBadRequest, "invalid request")
	}

	delete(req, "id")
	delete(req, "created_at")
	delete(req, "created_by")

	err := ctrl.taskService.UpdateTask(c.Context(), taskID, req, companyID)
	if err != nil {
		ctrl.logger.Error("update task failed", zap.Error(err))
		return utils.JSONError(c, http.StatusBadRequest, err.Error())
	}

	return utils.JSONSuccess(c, http.StatusOK, map[string]string{"status": "updated"})
}

func (ctrl *TaskController) DeleteTask(c *fiber.Ctx) error {
	taskID := c.Params("id")
	companyID := c.Locals(constants.ContextCompanyId).(string)

	err := ctrl.taskService.DeleteTask(c.Context(), taskID, companyID)
	if err != nil {
		ctrl.logger.Error("delete task failed", zap.Error(err))
		return utils.JSONError(c, http.StatusInternalServerError, err.Error())
	}

	return utils.JSONSuccess(c, http.StatusOK, map[string]string{"status": "deleted"})
}

func (ctrl *TaskController) LogTime(c *fiber.Ctx) error {
	taskID := c.Params("id")
	companyID := c.Locals(constants.ContextCompanyId).(string)

	var req struct {
		Hours float64 `json:"hours"`
	}

	if err := c.BodyParser(&req); err != nil {
		return utils.JSONFail(c, http.StatusBadRequest, "invalid request")
	}

	err := ctrl.taskService.LogTime(c.Context(), taskID, req.Hours, companyID)
	if err != nil {
		ctrl.logger.Error("log time failed", zap.Error(err))
		return utils.JSONError(c, http.StatusBadRequest, err.Error())
	}

	return utils.JSONSuccess(c, http.StatusOK, map[string]string{"status": "time_logged"})
}
