package services

import (
	"context"
	"errors"
	"fmt"

	"github.com/doug-martin/goqu/v9"

	"github.com/employeepro/backend/models"
)

type TaskService struct {
	taskModel *models.TaskModel
	db        *goqu.Database
}

func NewTaskService(taskModel *models.TaskModel, db *goqu.Database) *TaskService {
	return &TaskService{
		taskModel: taskModel,
		db:        db,
	}
}

func (svc *TaskService) CreateTask(ctx context.Context, task models.Task, companyID string) (models.Task, error) {
	if task.Title == "" {
		return models.Task{}, errors.New("title is required")
	}
	if task.AssignedTo == "" {
		return models.Task{}, errors.New("assigned_to is required")
	}
	if task.CreatedBy == "" {
		return models.Task{}, errors.New("created_by is required")
	}

	validStatuses := map[string]bool{
		"todo":        true,
		"in_progress": true,
		"review":      true,
		"done":        true,
	}
	if task.Status != "" && !validStatuses[task.Status] {
		return models.Task{}, fmt.Errorf("invalid status: %s", task.Status)
	}

	validPriorities := map[string]bool{
		"low":      true,
		"medium":   true,
		"high":     true,
		"critical": true,
	}
	if task.Priority != "" && !validPriorities[task.Priority] {
		return models.Task{}, fmt.Errorf("invalid priority: %s", task.Priority)
	}

	return svc.taskModel.CreateTask(task, companyID)
}

func (svc *TaskService) GetTaskByID(ctx context.Context, taskID string, companyID string) (models.Task, error) {
	return svc.taskModel.GetTaskByID(taskID, companyID)
}

func (svc *TaskService) GetTasksByAssignee(ctx context.Context, assigneeID string, companyID string) ([]models.Task, error) {
	return svc.taskModel.GetTasksByAssignee(assigneeID, companyID)
}

func (svc *TaskService) GetTasksByTeam(ctx context.Context, memberIDs []string, companyID string) ([]models.Task, error) {
	return svc.taskModel.GetTasksByTeam(memberIDs, companyID)
}

func (svc *TaskService) UpdateTaskStatus(ctx context.Context, taskID, status string, companyID string) error {
	validStatuses := map[string]bool{
		"todo":        true,
		"in_progress": true,
		"review":      true,
		"done":        true,
	}
	if !validStatuses[status] {
		return fmt.Errorf("invalid status: %s", status)
	}

	return svc.taskModel.UpdateTaskStatus(taskID, status, companyID)
}

func (svc *TaskService) UpdateTask(ctx context.Context, taskID string, updates map[string]interface{}, companyID string) error {
	if len(updates) == 0 {
		return errors.New("no updates provided")
	}

	return svc.taskModel.UpdateTask(taskID, updates, companyID)
}

func (svc *TaskService) DeleteTask(ctx context.Context, taskID string, companyID string) error {
	return svc.taskModel.DeleteTask(taskID, companyID)
}

func (svc *TaskService) LogTime(ctx context.Context, taskID string, hours float64, companyID string) error {
	if hours <= 0 {
		return errors.New("hours must be positive")
	}
	return svc.taskModel.UpdateSpentHours(taskID, hours, companyID)
}
