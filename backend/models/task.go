package models

import (
	"database/sql"
	"time"

	"github.com/doug-martin/goqu/v9"
	"github.com/rs/xid"
)

const TasksTable = "tasks"

type Task struct {
	ID             string   `json:"id"`
	Title          string   `json:"title" db:"title" validate:"required"`
	Description    *string  `json:"description,omitempty" db:"description"`
	AssignedTo     string   `json:"assigned_to" db:"assigned_to" validate:"required"`
	CreatedBy      string   `json:"created_by" db:"created_by" validate:"required"`
	Status         string   `json:"status" db:"status"`
	Priority       string   `json:"priority" db:"priority"`
	Deadline       *string  `json:"deadline,omitempty" db:"deadline"`
	EstimatedHours *float64 `json:"estimated_hours,omitempty" db:"estimated_hours"`
	SpentHours     *float64 `json:"spent_hours" db:"spent_hours"`
	Category       *string  `json:"category,omitempty" db:"category"`
	CreatedAt      string   `json:"created_at,omitempty" db:"created_at"`
	UpdatedAt      string   `json:"updated_at,omitempty" db:"updated_at"`
	DeletedAt      *string  `json:"deleted_at,omitempty" db:"deleted_at"`
}

type TaskModel struct {
	db *goqu.Database
}

func InitTaskModel(goqu *goqu.Database) (TaskModel, error) {
	return TaskModel{db: goqu}, nil
}

func (model *TaskModel) CreateTask(task Task, companyID string) (Task, error) {
	task.ID = xid.New().String()
	task.Status = "todo"
	task.Priority = "medium"
	now := time.Now().Format("2006-01-02 15:04:05")
	task.CreatedAt = now
	task.UpdatedAt = now

	_, err := model.db.Insert(TasksTable).Rows(goqu.Record{
		"id":              task.ID,
		"title":           task.Title,
		"description":     task.Description,
		"assigned_to":     task.AssignedTo,
		"created_by":      task.CreatedBy,
		"status":          task.Status,
		"priority":        task.Priority,
		"deadline":        task.Deadline,
		"estimated_hours": task.EstimatedHours,
		"spent_hours":     task.SpentHours,
		"category":        task.Category,
		"created_at":      now,
		"updated_at":      now,
		"company_id":      companyID,
	}).Executor().Exec()
	if err != nil {
		return task, err
	}
	return model.GetTaskByID(task.ID, companyID)
}

func (model *TaskModel) GetTaskByID(id string, companyID string) (Task, error) {
	task := Task{}
	found, err := model.db.From(TasksTable).Where(goqu.Ex{"id": id, "company_id": companyID}).ScanStruct(&task)
	if err != nil {
		return task, err
	}
	if !found {
		return task, sql.ErrNoRows
	}
	return task, nil
}

func (model *TaskModel) GetTasksByAssignee(assigneeID string, companyID string) ([]Task, error) {
	var tasks []Task
	err := model.db.From(TasksTable).
		Where(goqu.Ex{"assigned_to": assigneeID, "company_id": companyID}).
		Order(goqu.C("created_at").Desc()).
		ScanStructs(&tasks)
	return tasks, err
}

func (model *TaskModel) GetTasksByStatus(status string, companyID string) ([]Task, error) {
	var tasks []Task
	err := model.db.From(TasksTable).
		Where(goqu.Ex{"status": status, "company_id": companyID}).
		Order(goqu.C("created_at").Desc()).
		ScanStructs(&tasks)
	return tasks, err
}

func (model *TaskModel) GetTasksByCreator(creatorID string, companyID string) ([]Task, error) {
	var tasks []Task
	err := model.db.From(TasksTable).
		Where(goqu.Ex{"created_by": creatorID, "company_id": companyID}).
		Order(goqu.C("created_at").Desc()).
		ScanStructs(&tasks)
	return tasks, err
}

func (model *TaskModel) GetTasksByTeam(memberIDs []string, companyID string) ([]Task, error) {
	var tasks []Task
	err := model.db.From(TasksTable).
		Where(goqu.Ex{"assigned_to": memberIDs, "company_id": companyID}).
		Order(goqu.C("created_at").Desc()).
		ScanStructs(&tasks)
	return tasks, err
}

func (model *TaskModel) UpdateTaskStatus(taskID, status string, companyID string) error {
	_, err := model.db.Update(TasksTable).Set(goqu.Record{
		"status":     status,
		"updated_at": time.Now().Format("2006-01-02 15:04:05"),
	}).Where(goqu.Ex{"id": taskID, "company_id": companyID}).Executor().Exec()
	return err
}

func (model *TaskModel) UpdateTask(taskID string, updates map[string]interface{}, companyID string) error {
	updates["updated_at"] = time.Now().Format("2006-01-02 15:04:05")
	_, err := model.db.Update(TasksTable).Set(updates).
		Where(goqu.Ex{"id": taskID, "company_id": companyID}).Executor().Exec()
	return err
}

func (model *TaskModel) DeleteTask(taskID string, companyID string) error {
	_, err := model.db.Update(TasksTable).Set(goqu.Record{
		"deleted_at": time.Now().Format("2006-01-02 15:04:05"),
		"updated_at": time.Now().Format("2006-01-02 15:04:05"),
	}).Where(goqu.Ex{"id": taskID, "company_id": companyID}).Executor().Exec()
	return err
}

func (model *TaskModel) UpdateSpentHours(taskID string, hours float64, companyID string) error {
	_, err := model.db.Update(TasksTable).Set(goqu.Record{
		"spent_hours": goqu.L("spent_hours + ?", hours),
		"updated_at":  time.Now().Format("2006-01-02 15:04:05"),
	}).Where(goqu.Ex{"id": taskID, "company_id": companyID}).Executor().Exec()
	return err
}

func (model *TaskModel) CountTasksByStatus(status string, companyID string) (int64, error) {
	count, err := model.db.From(TasksTable).Where(goqu.Ex{"status": status, "company_id": companyID}).Count()
	return count, err
}
