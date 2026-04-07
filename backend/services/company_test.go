package services_test

import (
	"context"
	"testing"

	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"

	"github.com/employeepro/backend/models"
	"github.com/employeepro/backend/services"
	"github.com/employeepro/backend/testutil"
)

func TestCompanyService_CreateCompany(t *testing.T) {
	db, cleanup := testutil.SetupTestDB(t)
	defer cleanup()

	fixtures, err := testutil.CreateTestFixtures(db)
	require.NoError(t, err)

	companyModel, err := models.InitCompanyModel(db)
	require.NoError(t, err)
	userModel, err := models.InitUserModel(db)
	require.NoError(t, err)

	svc := services.NewCompanyService(&companyModel, &userModel)

	company, err := svc.CreateCompany("New Corp", "new-corp", "A new company", fixtures.Admin.Email)
	require.NoError(t, err)
	assert.Equal(t, "New Corp", company.Name)
	assert.Equal(t, "new-corp", company.Slug)

	member, err := companyModel.GetMember(company.ID, fixtures.Admin.ID)
	require.NoError(t, err)
	assert.Equal(t, "owner", member.Role)
}

func TestCompanyService_CreateCompany_SlugExists(t *testing.T) {
	db, cleanup := testutil.SetupTestDB(t)
	defer cleanup()

	fixtures, err := testutil.CreateTestFixtures(db)
	require.NoError(t, err)

	companyModel, err := models.InitCompanyModel(db)
	require.NoError(t, err)
	userModel, err := models.InitUserModel(db)
	require.NoError(t, err)

	svc := services.NewCompanyService(&companyModel, &userModel)

	_, err = svc.CreateCompany("Dup Corp", fixtures.Company.Slug, "Duplicate slug", fixtures.Admin.Email)
	assert.Error(t, err)
	assert.Contains(t, err.Error(), "COMPANY_SLUG_EXISTS")
}

func TestCompanyService_GetCompanyByID(t *testing.T) {
	db, cleanup := testutil.SetupTestDB(t)
	defer cleanup()

	fixtures, err := testutil.CreateTestFixtures(db)
	require.NoError(t, err)

	companyModel, err := models.InitCompanyModel(db)
	require.NoError(t, err)
	userModel, err := models.InitUserModel(db)
	require.NoError(t, err)

	svc := services.NewCompanyService(&companyModel, &userModel)

	company, err := svc.GetCompanyByID(fixtures.CompanyID)
	require.NoError(t, err)
	assert.Equal(t, fixtures.CompanyID, company.ID)
}

func TestCompanyService_GetCompaniesForEmployee(t *testing.T) {
	db, cleanup := testutil.SetupTestDB(t)
	defer cleanup()

	fixtures, err := testutil.CreateTestFixtures(db)
	require.NoError(t, err)

	companyModel, err := models.InitCompanyModel(db)
	require.NoError(t, err)
	userModel, err := models.InitUserModel(db)
	require.NoError(t, err)

	svc := services.NewCompanyService(&companyModel, &userModel)

	companies, err := svc.GetCompaniesForEmployee(fixtures.Employee.ID)
	require.NoError(t, err)
	assert.Len(t, companies, 1)
	assert.Equal(t, fixtures.CompanyID, companies[0].ID)
}

func TestCompanyService_VerifyMembership(t *testing.T) {
	db, cleanup := testutil.SetupTestDB(t)
	defer cleanup()

	fixtures, err := testutil.CreateTestFixtures(db)
	require.NoError(t, err)

	companyModel, err := models.InitCompanyModel(db)
	require.NoError(t, err)
	userModel, err := models.InitUserModel(db)
	require.NoError(t, err)

	svc := services.NewCompanyService(&companyModel, &userModel)

	member, err := svc.VerifyMembership(fixtures.CompanyID, fixtures.Employee.ID)
	require.NoError(t, err)
	assert.Equal(t, fixtures.Employee.ID, member.EmployeeID)
	assert.Equal(t, "employee", member.Role)
}

func TestCompanyService_VerifyMembership_NotMember(t *testing.T) {
	db, cleanup := testutil.SetupTestDB(t)
	defer cleanup()

	fixtures, err := testutil.CreateTestFixtures(db)
	require.NoError(t, err)

	companyModel, err := models.InitCompanyModel(db)
	require.NoError(t, err)
	userModel, err := models.InitUserModel(db)
	require.NoError(t, err)

	svc := services.NewCompanyService(&companyModel, &userModel)

	_, err = svc.VerifyMembership(fixtures.CompanyID, "nonexistent-user")
	assert.Error(t, err)
	assert.Contains(t, err.Error(), "NOT_COMPANY_MEMBER")
}

func TestCompanyService_AddMemberToCompany(t *testing.T) {
	db, cleanup := testutil.SetupTestDB(t)
	defer cleanup()

	fixtures, err := testutil.CreateTestFixtures(db)
	require.NoError(t, err)

	companyModel, err := models.InitCompanyModel(db)
	require.NoError(t, err)
	userModel, err := models.InitUserModel(db)
	require.NoError(t, err)

	svc := services.NewCompanyService(&companyModel, &userModel)

	newEmployee := models.User{
		ID:           "new-emp-001",
		Name:         "New Employee",
		Email:        "newemp@test.com",
		PasswordHash: "hashed",
		Role:         "employee",
	}
	_, err = userModel.InsertUser(newEmployee)
	require.NoError(t, err)

	err = svc.AddMemberToCompany(fixtures.CompanyID, newEmployee.ID, "employee")
	require.NoError(t, err)

	member, err := companyModel.GetMember(fixtures.CompanyID, newEmployee.ID)
	require.NoError(t, err)
	assert.Equal(t, "employee", member.Role)
}

func TestCompanyService_AddMemberToCompany_AlreadyMember(t *testing.T) {
	db, cleanup := testutil.SetupTestDB(t)
	defer cleanup()

	fixtures, err := testutil.CreateTestFixtures(db)
	require.NoError(t, err)

	companyModel, err := models.InitCompanyModel(db)
	require.NoError(t, err)
	userModel, err := models.InitUserModel(db)
	require.NoError(t, err)

	svc := services.NewCompanyService(&companyModel, &userModel)

	err = svc.AddMemberToCompany(fixtures.CompanyID, fixtures.Employee.ID, "employee")
	assert.Error(t, err)
	assert.Contains(t, err.Error(), "ALREADY_COMPANY_MEMBER")
}

func TestCompanyService_RemoveMemberFromCompany(t *testing.T) {
	db, cleanup := testutil.SetupTestDB(t)
	defer cleanup()

	fixtures, err := testutil.CreateTestFixtures(db)
	require.NoError(t, err)

	companyModel, err := models.InitCompanyModel(db)
	require.NoError(t, err)
	userModel, err := models.InitUserModel(db)
	require.NoError(t, err)

	svc := services.NewCompanyService(&companyModel, &userModel)

	err = svc.RemoveMemberFromCompany(fixtures.CompanyID, fixtures.Employee.ID)
	require.NoError(t, err)

	_, err = companyModel.GetMember(fixtures.CompanyID, fixtures.Employee.ID)
	assert.Error(t, err)
}

func TestCompanyService_UpdateMemberRole(t *testing.T) {
	db, cleanup := testutil.SetupTestDB(t)
	defer cleanup()

	fixtures, err := testutil.CreateTestFixtures(db)
	require.NoError(t, err)

	companyModel, err := models.InitCompanyModel(db)
	require.NoError(t, err)
	userModel, err := models.InitUserModel(db)
	require.NoError(t, err)

	svc := services.NewCompanyService(&companyModel, &userModel)

	err = svc.UpdateMemberRole(fixtures.CompanyID, fixtures.Employee.ID, "manager")
	require.NoError(t, err)

	member, err := companyModel.GetMember(fixtures.CompanyID, fixtures.Employee.ID)
	require.NoError(t, err)
	assert.Equal(t, "manager", member.Role)
}

func TestTaskService_CreateTask_CompanyScoped(t *testing.T) {
	db, cleanup := testutil.SetupTestDB(t)
	defer cleanup()

	fixtures, err := testutil.CreateTestFixtures(db)
	require.NoError(t, err)

	taskModel, err := models.InitTaskModel(db)
	require.NoError(t, err)

	svc := services.NewTaskService(&taskModel, db)

	task, err := svc.CreateTask(context.Background(), models.Task{
		Title:      "Company Task",
		AssignedTo: fixtures.Employee.ID,
		CreatedBy:  fixtures.Manager.ID,
	}, fixtures.CompanyID)
	require.NoError(t, err)
	assert.NotEmpty(t, task.ID)
	assert.Equal(t, "Company Task", task.Title)
	assert.Equal(t, "todo", task.Status)
}

func TestTaskService_GetTasksByAssignee_CompanyScoped(t *testing.T) {
	db, cleanup := testutil.SetupTestDB(t)
	defer cleanup()

	fixtures, err := testutil.CreateTestFixtures(db)
	require.NoError(t, err)

	taskModel, err := models.InitTaskModel(db)
	require.NoError(t, err)

	svc := services.NewTaskService(&taskModel, db)

	_, err = testutil.CreateTestTask(db, fixtures.CompanyID, fixtures.Employee.ID, fixtures.Manager.ID)
	require.NoError(t, err)

	_, err = testutil.CreateTestTask(db, fixtures.CompanyID, fixtures.Employee.ID, fixtures.Manager.ID)
	require.NoError(t, err)

	tasks, err := svc.GetTasksByAssignee(context.Background(), fixtures.Employee.ID, fixtures.CompanyID)
	require.NoError(t, err)
	assert.Len(t, tasks, 2)
}

func TestTaskService_UpdateTaskStatus_CompanyScoped(t *testing.T) {
	db, cleanup := testutil.SetupTestDB(t)
	defer cleanup()

	fixtures, err := testutil.CreateTestFixtures(db)
	require.NoError(t, err)

	taskModel, err := models.InitTaskModel(db)
	require.NoError(t, err)

	svc := services.NewTaskService(&taskModel, db)

	task, err := testutil.CreateTestTask(db, fixtures.CompanyID, fixtures.Employee.ID, fixtures.Manager.ID)
	require.NoError(t, err)

	err = svc.UpdateTaskStatus(context.Background(), task.ID, "in_progress", fixtures.CompanyID)
	require.NoError(t, err)

	updated, err := taskModel.GetTaskByID(task.ID, fixtures.CompanyID)
	require.NoError(t, err)
	assert.Equal(t, "in_progress", updated.Status)
}

func TestTaskService_UpdateTaskStatus_InvalidStatus(t *testing.T) {
	db, cleanup := testutil.SetupTestDB(t)
	defer cleanup()

	fixtures, err := testutil.CreateTestFixtures(db)
	require.NoError(t, err)

	taskModel, err := models.InitTaskModel(db)
	require.NoError(t, err)

	svc := services.NewTaskService(&taskModel, db)

	task, err := testutil.CreateTestTask(db, fixtures.CompanyID, fixtures.Employee.ID, fixtures.Manager.ID)
	require.NoError(t, err)

	err = svc.UpdateTaskStatus(context.Background(), task.ID, "invalid_status", fixtures.CompanyID)
	assert.Error(t, err)
	assert.Contains(t, err.Error(), "invalid status")
}

func TestTaskService_DeleteTask_CompanyScoped(t *testing.T) {
	db, cleanup := testutil.SetupTestDB(t)
	defer cleanup()

	fixtures, err := testutil.CreateTestFixtures(db)
	require.NoError(t, err)

	taskModel, err := models.InitTaskModel(db)
	require.NoError(t, err)

	svc := services.NewTaskService(&taskModel, db)

	task, err := testutil.CreateTestTask(db, fixtures.CompanyID, fixtures.Employee.ID, fixtures.Manager.ID)
	require.NoError(t, err)

	err = svc.DeleteTask(context.Background(), task.ID, fixtures.CompanyID)
	require.NoError(t, err)

	deleted, err := taskModel.GetTaskByID(task.ID, fixtures.CompanyID)
	require.NoError(t, err)
	assert.NotNil(t, deleted.DeletedAt)
}

func TestTaskService_LogTime_CompanyScoped(t *testing.T) {
	db, cleanup := testutil.SetupTestDB(t)
	defer cleanup()

	fixtures, err := testutil.CreateTestFixtures(db)
	require.NoError(t, err)

	taskModel, err := models.InitTaskModel(db)
	require.NoError(t, err)

	svc := services.NewTaskService(&taskModel, db)

	task, err := testutil.CreateTestTask(db, fixtures.CompanyID, fixtures.Employee.ID, fixtures.Manager.ID)
	require.NoError(t, err)

	err = svc.LogTime(context.Background(), task.ID, 2.5, fixtures.CompanyID)
	require.NoError(t, err)

	updated, err := taskModel.GetTaskByID(task.ID, fixtures.CompanyID)
	require.NoError(t, err)
	assert.Equal(t, 2.5, *updated.SpentHours)
}

func TestTaskService_LogTime_NegativeHours(t *testing.T) {
	db, cleanup := testutil.SetupTestDB(t)
	defer cleanup()

	fixtures, err := testutil.CreateTestFixtures(db)
	require.NoError(t, err)

	taskModel, err := models.InitTaskModel(db)
	require.NoError(t, err)

	svc := services.NewTaskService(&taskModel, db)

	task, err := testutil.CreateTestTask(db, fixtures.CompanyID, fixtures.Employee.ID, fixtures.Manager.ID)
	require.NoError(t, err)

	err = svc.LogTime(context.Background(), task.ID, -1.0, fixtures.CompanyID)
	assert.Error(t, err)
	assert.Contains(t, err.Error(), "hours must be positive")
}

func TestTaskService_CreateTask_MissingTitle(t *testing.T) {
	db, cleanup := testutil.SetupTestDB(t)
	defer cleanup()

	fixtures, err := testutil.CreateTestFixtures(db)
	require.NoError(t, err)

	taskModel, err := models.InitTaskModel(db)
	require.NoError(t, err)

	svc := services.NewTaskService(&taskModel, db)

	_, err = svc.CreateTask(context.Background(), models.Task{
		AssignedTo: fixtures.Employee.ID,
		CreatedBy:  fixtures.Manager.ID,
	}, fixtures.CompanyID)
	assert.Error(t, err)
	assert.Contains(t, err.Error(), "title is required")
}

func TestTaskService_CreateTask_MissingAssignee(t *testing.T) {
	db, cleanup := testutil.SetupTestDB(t)
	defer cleanup()

	fixtures, err := testutil.CreateTestFixtures(db)
	require.NoError(t, err)

	taskModel, err := models.InitTaskModel(db)
	require.NoError(t, err)

	svc := services.NewTaskService(&taskModel, db)

	_, err = svc.CreateTask(context.Background(), models.Task{
		Title:     "No Assignee",
		CreatedBy: fixtures.Manager.ID,
	}, fixtures.CompanyID)
	assert.Error(t, err)
	assert.Contains(t, err.Error(), "assigned_to is required")
}
