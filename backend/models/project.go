package models

import (
	"database/sql"
	"time"

	"github.com/doug-martin/goqu/v9"
	"github.com/rs/xid"
)

const ProjectsTable = "projects"
const ProjectMembersTable = "project_members"

type Project struct {
	ID          string     `json:"id"`
	CompanyID   string     `json:"company_id" db:"company_id"`
	Name        string     `json:"name" db:"name"`
	Description string     `json:"description,omitempty" db:"description"`
	Status      string     `json:"status" db:"status"`
	StartDate   *time.Time `json:"start_date,omitempty" db:"start_date"`
	EndDate     *time.Time `json:"end_date,omitempty" db:"end_date"`
	Budget      float64    `json:"budget,omitempty" db:"budget"`
	CreatedBy   string     `json:"created_by" db:"created_by"`
	CreatedAt   time.Time  `json:"created_at,omitempty" db:"created_at"`
	UpdatedAt   time.Time  `json:"updated_at,omitempty" db:"updated_at"`
}

type ProjectMember struct {
	ID         string    `json:"id"`
	ProjectID  string    `json:"project_id" db:"project_id"`
	EmployeeID string    `json:"employee_id" db:"employee_id"`
	Role       string    `json:"role" db:"role"`
	JoinedAt   time.Time `json:"joined_at,omitempty" db:"joined_at"`
}

type ProjectModel struct {
	db *goqu.Database
}

func InitProjectModel(goqu *goqu.Database) (ProjectModel, error) {
	return ProjectModel{db: goqu}, nil
}

func (model *ProjectModel) CreateProject(project Project) (Project, error) {
	project.ID = xid.New().String()
	project.Status = "active"
	project.CreatedAt = time.Now()
	project.UpdatedAt = time.Now()

	_, err := model.db.Insert(ProjectsTable).Rows(goqu.Record{
		"id":          project.ID,
		"company_id":  project.CompanyID,
		"name":        project.Name,
		"description": project.Description,
		"status":      project.Status,
		"start_date":  project.StartDate,
		"end_date":    project.EndDate,
		"budget":      project.Budget,
		"created_by":  project.CreatedBy,
		"created_at":  project.CreatedAt,
		"updated_at":  project.UpdatedAt,
	}).Executor().Exec()
	if err != nil {
		return project, err
	}
	return model.GetProjectByID(project.ID, project.CompanyID)
}

func (model *ProjectModel) GetProjectByID(id, companyID string) (Project, error) {
	project := Project{}
	found, err := model.db.From(ProjectsTable).
		Where(goqu.Ex{"id": id, "company_id": companyID}).
		ScanStruct(&project)
	if err != nil {
		return project, err
	}
	if !found {
		return project, sql.ErrNoRows
	}
	return project, nil
}

func (model *ProjectModel) GetProjectsByCompany(companyID string) ([]Project, error) {
	var projects []Project
	err := model.db.From(ProjectsTable).
		Where(goqu.Ex{"company_id": companyID}).
		Order(goqu.C("created_at").Desc()).
		ScanStructs(&projects)
	return projects, err
}

func (model *ProjectModel) UpdateProject(id string, updates map[string]interface{}, companyID string) error {
	updates["updated_at"] = time.Now()
	_, err := model.db.Update(ProjectsTable).Set(updates).
		Where(goqu.Ex{"id": id, "company_id": companyID}).Executor().Exec()
	return err
}

func (model *ProjectModel) DeleteProject(id, companyID string) error {
	_, err := model.db.Delete(ProjectsTable).
		Where(goqu.Ex{"id": id, "company_id": companyID}).Executor().Exec()
	return err
}

func (model *ProjectModel) AddMember(member ProjectMember) error {
	member.ID = xid.New().String()
	member.JoinedAt = time.Now()
	_, err := model.db.Insert(ProjectMembersTable).Rows(goqu.Record{
		"id":          member.ID,
		"project_id":  member.ProjectID,
		"employee_id": member.EmployeeID,
		"role":        member.Role,
		"joined_at":   member.JoinedAt,
	}).Executor().Exec()
	return err
}

func (model *ProjectModel) GetMembersByProject(projectID string) ([]ProjectMember, error) {
	var members []ProjectMember
	err := model.db.From(ProjectMembersTable).
		Where(goqu.Ex{"project_id": projectID}).
		ScanStructs(&members)
	return members, err
}

func (model *ProjectModel) RemoveMember(projectID, employeeID string) error {
	_, err := model.db.Delete(ProjectMembersTable).
		Where(goqu.Ex{"project_id": projectID, "employee_id": employeeID}).Executor().Exec()
	return err
}
