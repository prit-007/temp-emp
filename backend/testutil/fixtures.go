package testutil

import (
	"time"

	"github.com/doug-martin/goqu/v9"
	"github.com/rs/xid"

	"github.com/employeepro/backend/constants"
	"github.com/employeepro/backend/models"
	"github.com/employeepro/backend/utils"
)

type TestFixtures struct {
	DB        *goqu.Database
	Owner     models.User
	Admin     models.User
	Manager   models.User
	Employee  models.User
	Company   models.Company
	CompanyID string
}

func CreateTestFixtures(db *goqu.Database) (*TestFixtures, error) {
	fixtures := &TestFixtures{DB: db}

	hashedPassword, _ := utils.HashPassword("testpassword123")
	joiningDate := time.Now().AddDate(0, -6, 0).Format("2006-01-02")

	fixtures.Owner = models.User{
		ID:           xid.New().String(),
		Name:         "Test Owner",
		Email:        "owner@test.com",
		PasswordHash: hashedPassword,
		Role:         "owner",
		JoiningDate:  joiningDate,
		Status:       "active",
	}

	fixtures.Admin = models.User{
		ID:           xid.New().String(),
		Name:         "Test Admin",
		Email:        "admin@test.com",
		PasswordHash: hashedPassword,
		Role:         "admin",
		JoiningDate:  joiningDate,
		Status:       "active",
	}

	fixtures.Manager = models.User{
		ID:           xid.New().String(),
		Name:         "Test Manager",
		Email:        "manager@test.com",
		PasswordHash: hashedPassword,
		Role:         "manager",
		JoiningDate:  joiningDate,
		Status:       "active",
	}

	fixtures.Employee = models.User{
		ID:           xid.New().String(),
		Name:         "Test Employee",
		Email:        "employee@test.com",
		PasswordHash: hashedPassword,
		Role:         "employee",
		JoiningDate:  joiningDate,
		Status:       "active",
	}

	users := []models.User{fixtures.Owner, fixtures.Admin, fixtures.Manager, fixtures.Employee}
	for i := range users {
		_, err := db.Insert(models.UserTable).Rows(goqu.Record{
			"id":            users[i].ID,
			"name":          users[i].Name,
			"email":         users[i].Email,
			"password_hash": users[i].PasswordHash,
			"role":          users[i].Role,
			"joining_date":  users[i].JoiningDate,
			"status":        users[i].Status,
		}).Executor().Exec()
		if err != nil {
			return nil, err
		}
	}

	fixtures.Company = models.Company{
		ID:          xid.New().String(),
		Name:        "Test Company",
		Slug:        "test-company",
		Description: "A test company",
		OwnerID:     fixtures.Owner.ID,
		Status:      constants.CompanyStatusActive,
	}

	_, err := db.Insert(models.CompanyTable).Rows(goqu.Record{
		"id":          fixtures.Company.ID,
		"name":        fixtures.Company.Name,
		"slug":        fixtures.Company.Slug,
		"description": fixtures.Company.Description,
		"owner_id":    fixtures.Company.OwnerID,
		"status":      fixtures.Company.Status,
		"settings":    "{}",
	}).Executor().Exec()
	if err != nil {
		return nil, err
	}
	fixtures.CompanyID = fixtures.Company.ID

	members := []struct {
		user models.User
		role string
	}{
		{fixtures.Owner, constants.RoleOwner},
		{fixtures.Admin, constants.RoleAdmin},
		{fixtures.Manager, constants.RoleManager},
		{fixtures.Employee, constants.RoleEmployee},
	}
	for i := range members {
		_, err := db.Insert(models.CompanyMemberTable).Rows(goqu.Record{
			"id":          xid.New().String(),
			"company_id":  fixtures.CompanyID,
			"employee_id": members[i].user.ID,
			"role":        members[i].role,
			"status":      "active",
		}).Executor().Exec()
		if err != nil {
			return nil, err
		}
	}

	return fixtures, nil
}

func CreateTestTask(db *goqu.Database, companyID, assignedTo, createdBy string) (models.Task, error) {
	task := models.Task{
		ID:         xid.New().String(),
		Title:      "Test Task",
		AssignedTo: assignedTo,
		CreatedBy:  createdBy,
		Status:     "todo",
		Priority:   "medium",
	}

	_, err := db.Insert(models.TasksTable).Rows(goqu.Record{
		"id":          task.ID,
		"title":       task.Title,
		"assigned_to": task.AssignedTo,
		"created_by":  task.CreatedBy,
		"status":      task.Status,
		"priority":    task.Priority,
		"company_id":  companyID,
	}).Executor().Exec()
	if err != nil {
		return task, err
	}

	return task, nil
}
