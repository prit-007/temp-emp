package services

import (
	"context"
	"testing"
	"time"

	"github.com/doug-martin/goqu/v9"
	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
	"go.uber.org/zap"

	"github.com/employeepro/backend/models"
	"github.com/employeepro/backend/pkg/events"
	"github.com/employeepro/backend/testutil"
)

func newTestEventBus() *events.Events {
	return events.NewEventBus(zap.NewNop())
}

func TestUserService_RegisterUser(t *testing.T) {
	db, cleanup := testutil.SetupTestDB(t)
	defer cleanup()

	userModel, err := models.InitUserModel(db)
	require.NoError(t, err)

	svc := NewUserService(&userModel)

	user := models.User{
		Name:         "New User",
		Email:        "newuser@test.com",
		PasswordHash: "plainpassword123",
		Role:         "employee",
		JoiningDate:  "2026-01-01",
	}

	result, err := svc.RegisterUser(user)
	require.NoError(t, err)

	assert.NotEmpty(t, result.ID)
	assert.Equal(t, "New User", result.Name)
	assert.Equal(t, "newuser@test.com", result.Email)
	assert.Equal(t, "active", result.Status)
	assert.NotEqual(t, "plainpassword123", result.PasswordHash)
}

func TestUserService_RegisterUser_HashesPassword(t *testing.T) {
	db, cleanup := testutil.SetupTestDB(t)
	defer cleanup()

	userModel, err := models.InitUserModel(db)
	require.NoError(t, err)

	svc := NewUserService(&userModel)

	plainPassword := "TestPassword123!"
	user := models.User{
		Name:         "Hash Test User",
		Email:        "hashtest@test.com",
		PasswordHash: plainPassword,
		Role:         "employee",
		JoiningDate:  "2026-01-01",
	}

	result, err := svc.RegisterUser(user)
	require.NoError(t, err)

	assert.NotEqual(t, plainPassword, result.PasswordHash)
	assert.NotEmpty(t, result.PasswordHash)
	assert.Greater(t, len(result.PasswordHash), 20)
}

func TestUserService_RegisterUser_DuplicateEmail(t *testing.T) {
	db, cleanup := testutil.SetupTestDB(t)
	defer cleanup()

	fixtures, err := testutil.CreateTestFixtures(db)
	require.NoError(t, err)

	userModel, err := models.InitUserModel(db)
	require.NoError(t, err)

	svc := NewUserService(&userModel)

	user := models.User{
		Name:         "Duplicate User",
		Email:        fixtures.Admin.Email,
		PasswordHash: "password123",
		Role:         "employee",
		JoiningDate:  "2026-01-01",
	}

	_, err = svc.RegisterUser(user)
	assert.Error(t, err)
}

func TestUserService_GetUser(t *testing.T) {
	db, cleanup := testutil.SetupTestDB(t)
	defer cleanup()

	fixtures, err := testutil.CreateTestFixtures(db)
	require.NoError(t, err)

	userModel, err := models.InitUserModel(db)
	require.NoError(t, err)

	svc := NewUserService(&userModel)

	user, err := svc.GetUser(fixtures.Admin.ID)
	require.NoError(t, err)

	assert.Equal(t, fixtures.Admin.ID, user.ID)
	assert.Equal(t, fixtures.Admin.Email, user.Email)
	assert.Equal(t, fixtures.Admin.Name, user.Name)
}

func TestUserService_GetUser_NotFound(t *testing.T) {
	db, cleanup := testutil.SetupTestDB(t)
	defer cleanup()

	userModel, err := models.InitUserModel(db)
	require.NoError(t, err)

	svc := NewUserService(&userModel)

	_, err = svc.GetUser("nonexistent-id")
	assert.Error(t, err)
}

func TestUserService_Authenticate(t *testing.T) {
	db, cleanup := testutil.SetupTestDB(t)
	defer cleanup()

	fixtures, err := testutil.CreateTestFixtures(db)
	require.NoError(t, err)

	userModel, err := models.InitUserModel(db)
	require.NoError(t, err)

	svc := NewUserService(&userModel)

	user, err := svc.Authenticate(fixtures.Admin.Email, "testpassword123")
	require.NoError(t, err)

	assert.Equal(t, fixtures.Admin.ID, user.ID)
	assert.Equal(t, fixtures.Admin.Email, user.Email)
}

func TestUserService_Authenticate_InvalidPassword(t *testing.T) {
	db, cleanup := testutil.SetupTestDB(t)
	defer cleanup()

	fixtures, err := testutil.CreateTestFixtures(db)
	require.NoError(t, err)

	userModel, err := models.InitUserModel(db)
	require.NoError(t, err)

	svc := NewUserService(&userModel)

	_, err = svc.Authenticate(fixtures.Admin.Email, "wrongpassword")
	assert.Error(t, err)
}

func TestUserService_Authenticate_NonExistentUser(t *testing.T) {
	db, cleanup := testutil.SetupTestDB(t)
	defer cleanup()

	userModel, err := models.InitUserModel(db)
	require.NoError(t, err)

	svc := NewUserService(&userModel)

	_, err = svc.Authenticate("nonexistent@test.com", "anypassword")
	assert.Error(t, err)
}

func TestUserService_NewUserService(t *testing.T) {
	db, cleanup := testutil.SetupTestDB(t)
	defer cleanup()

	userModel, err := models.InitUserModel(db)
	require.NoError(t, err)

	svc := NewUserService(&userModel)
	assert.NotNil(t, svc)
	assert.NotNil(t, svc.userModel)
}

func TestUserService_RegisterUser_WithOptionalFields(t *testing.T) {
	db, cleanup := testutil.SetupTestDB(t)
	defer cleanup()

	userModel, err := models.InitUserModel(db)
	require.NoError(t, err)

	svc := NewUserService(&userModel)

	phone := "+1234567890"
	deptID := "dept-001"
	branchID := "branch-001"
	shiftID := "shift-001"
	managerID := "mgr-001"

	user := models.User{
		Name:         "Full User",
		Email:        "fulluser@test.com",
		PasswordHash: "password123",
		Phone:        &phone,
		DepartmentID: &deptID,
		BranchID:     &branchID,
		ShiftID:      &shiftID,
		Role:         "employee",
		JoiningDate:  "2026-01-01",
		ManagerID:    &managerID,
	}

	result, err := svc.RegisterUser(user)
	require.NoError(t, err)

	assert.Equal(t, phone, *result.Phone)
	assert.Equal(t, deptID, *result.DepartmentID)
	assert.Equal(t, branchID, *result.BranchID)
	assert.Equal(t, shiftID, *result.ShiftID)
	assert.Equal(t, managerID, *result.ManagerID)
}

func TestUserModel_GetByEmail(t *testing.T) {
	db, cleanup := testutil.SetupTestDB(t)
	defer cleanup()

	fixtures, err := testutil.CreateTestFixtures(db)
	require.NoError(t, err)

	userModel, err := models.InitUserModel(db)
	require.NoError(t, err)

	user, err := userModel.GetByEmail(fixtures.Employee.Email)
	require.NoError(t, err)

	assert.Equal(t, fixtures.Employee.ID, user.ID)
	assert.Equal(t, fixtures.Employee.Email, user.Email)
}

func TestUserModel_GetByEmail_NotFound(t *testing.T) {
	db, cleanup := testutil.SetupTestDB(t)
	defer cleanup()

	userModel, err := models.InitUserModel(db)
	require.NoError(t, err)

	_, err = userModel.GetByEmail("nonexistent@test.com")
	assert.Error(t, err)
}

func TestUserModel_CountUsers(t *testing.T) {
	db, cleanup := testutil.SetupTestDB(t)
	defer cleanup()

	_, err := testutil.CreateTestFixtures(db)
	require.NoError(t, err)

	userModel, err := models.InitUserModel(db)
	require.NoError(t, err)

	count, err := userModel.CountUsers()
	require.NoError(t, err)

	assert.GreaterOrEqual(t, count, int64(4))
}

func TestUserModel_UpdatePassword(t *testing.T) {
	db, cleanup := testutil.SetupTestDB(t)
	defer cleanup()

	fixtures, err := testutil.CreateTestFixtures(db)
	require.NoError(t, err)

	userModel, err := models.InitUserModel(db)
	require.NoError(t, err)

	newPasswordHash := "$2a$10$newpasswordhash123"
	updatedUser, err := userModel.UpdatePassword(fixtures.Employee.ID, newPasswordHash)
	require.NoError(t, err)

	assert.Equal(t, newPasswordHash, updatedUser.PasswordHash)
}

func TestUserService_RegisterUser_MultipleRoles(t *testing.T) {
	db, cleanup := testutil.SetupTestDB(t)
	defer cleanup()

	userModel, err := models.InitUserModel(db)
	require.NoError(t, err)

	svc := NewUserService(&userModel)

	roles := []string{"employee", "manager", "admin", "owner"}

	for i, role := range roles {
		user := models.User{
			Name:         "Role Test User " + role,
			Email:        "role" + role + string(rune('0'+i)) + "@test.com",
			PasswordHash: "password123",
			Role:         role,
			JoiningDate:  "2026-01-01",
		}

		result, err := svc.RegisterUser(user)
		require.NoError(t, err)
		assert.Equal(t, role, result.Role)
	}
}

func TestUserService_RegisterUser_EmptyFields(t *testing.T) {
	db, cleanup := testutil.SetupTestDB(t)
	defer cleanup()

	userModel, err := models.InitUserModel(db)
	require.NoError(t, err)

	svc := NewUserService(&userModel)

	tests := []struct {
		name   string
		user   models.User
		hasErr bool
	}{
		{
			name: "Empty name",
			user: models.User{
				Email:        "emptyname@test.com",
				PasswordHash: "password123",
				Role:         "employee",
				JoiningDate:  "2026-01-01",
			},
			hasErr: false,
		},
		{
			name: "Empty email",
			user: models.User{
				Name:         "Empty Email User",
				PasswordHash: "password123",
				Role:         "employee",
				JoiningDate:  "2026-01-01",
			},
			hasErr: false,
		},
	}

	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			_, err := svc.RegisterUser(tt.user)
			if tt.hasErr {
				assert.Error(t, err)
			} else {
				assert.NoError(t, err)
			}
		})
	}
}

func createLeaveType(t *testing.T, db *goqu.Database, name string, annualLimit float64, companyID string) models.LeaveType {
	now := time.Now().Format(time.RFC3339)
	leaveType := models.LeaveType{
		ID:          "lt-" + name,
		Name:        name,
		AnnualLimit: annualLimit,
		Description: name + " description",
		CreatedAt:   now,
	}

	_, err := db.Insert(models.LeaveTypesTable).Rows(goqu.Record{
		"id":           leaveType.ID,
		"name":         leaveType.Name,
		"annual_limit": leaveType.AnnualLimit,
		"description":  leaveType.Description,
		"created_at":   leaveType.CreatedAt,
		"company_id":   companyID,
	}).Executor().Exec()
	require.NoError(t, err)
	return leaveType
}

func createLeaveBalance(t *testing.T, db *goqu.Database, employeeID, leaveTypeID, companyID string, total float64) {
	_, err := db.Insert(models.LeaveBalancesTable).Rows(goqu.Record{
		"id":              "bal-" + leaveTypeID + "-" + employeeID,
		"employee_id":     employeeID,
		"leave_type_id":   leaveTypeID,
		"year":            2026,
		"total_available": total,
		"used":            0,
		"pending":         0,
		"available":       total,
		"as_of_date":      "2026-01-01",
		"updated_at":      time.Now().Format(time.RFC3339),
		"company_id":      companyID,
	}).Executor().Exec()
	require.NoError(t, err)
}

func TestLeaveService_FullWorkflow(t *testing.T) {
	db, cleanup := testutil.SetupTestDB(t)
	defer cleanup()

	fixtures, err := testutil.CreateTestFixtures(db)
	require.NoError(t, err)

	companyID := fixtures.CompanyID

	leaveModel, err := models.InitLeaveModel(db)
	require.NoError(t, err)

	eventBus := newTestEventBus()
	svc := NewLeaveService(&leaveModel, db, eventBus)

	leaveType := createLeaveType(t, db, "Annual Leave", 20, companyID)
	createLeaveBalance(t, db, fixtures.Employee.ID, leaveType.ID, companyID, 20)

	leaveTypes, err := svc.GetAllLeaveTypes(context.Background(), companyID)
	require.NoError(t, err)
	assert.NotEmpty(t, leaveTypes)

	request, err := svc.CreateLeaveRequest(
		context.Background(),
		fixtures.Employee.ID,
		leaveType.ID,
		time.Date(2026, 4, 10, 0, 0, 0, 0, time.UTC),
		time.Date(2026, 4, 12, 0, 0, 0, 0, time.UTC),
		"Family vacation",
		"",
		companyID,
	)
	require.NoError(t, err)
	assert.Equal(t, "pending", request.Status)
	assert.Equal(t, 3.0, request.DaysRequested)

	balance, err := svc.leaveModel.GetLeaveBalance(fixtures.Employee.ID, leaveType.ID, 2026, companyID)
	require.NoError(t, err)
	assert.Equal(t, 3.0, balance.Pending)

	err = svc.ApproveLeaveRequest(context.Background(), request.ID, fixtures.Manager.ID, companyID)
	require.NoError(t, err)

	approved, err := svc.leaveModel.GetLeaveRequestByID(request.ID)
	require.NoError(t, err)
	assert.Equal(t, "approved", approved.Status)
	require.NotNil(t, approved.ApprovedBy)
	assert.Equal(t, fixtures.Manager.ID, *approved.ApprovedBy)
}

func TestLeaveService_RejectWorkflow(t *testing.T) {
	db, cleanup := testutil.SetupTestDB(t)
	defer cleanup()

	fixtures, err := testutil.CreateTestFixtures(db)
	require.NoError(t, err)

	companyID := fixtures.CompanyID

	leaveModel, err := models.InitLeaveModel(db)
	require.NoError(t, err)

	eventBus := newTestEventBus()
	svc := NewLeaveService(&leaveModel, db, eventBus)

	leaveType, err := svc.CreateLeaveType(context.Background(), models.LeaveType{
		Name:        "Sick Leave",
		AnnualLimit: 10,
		Description: "Medical leave",
	}, companyID)
	require.NoError(t, err)

	_, err = db.Insert(models.LeaveBalancesTable).Rows(map[string]interface{}{
		"id":              "balance-002",
		"employee_id":     fixtures.Employee.ID,
		"leave_type_id":   leaveType.ID,
		"year":            2026,
		"total_available": 10,
		"used":            0,
		"pending":         0,
		"as_of_date":      "2026-01-01",
		"company_id":      companyID,
	}).Executor().Exec()
	require.NoError(t, err)

	request, err := svc.CreateLeaveRequest(
		context.Background(),
		fixtures.Employee.ID,
		leaveType.ID,
		time.Date(2026, 4, 15, 0, 0, 0, 0, time.UTC),
		time.Date(2026, 4, 16, 0, 0, 0, 0, time.UTC),
		"Not feeling well",
		"",
		companyID,
	)
	require.NoError(t, err)

	balanceBefore, err := svc.leaveModel.GetLeaveBalance(fixtures.Employee.ID, leaveType.ID, 2026, companyID)
	require.NoError(t, err)
	pendingBefore := balanceBefore.Pending

	err = svc.RejectLeaveRequest(context.Background(), request.ID, fixtures.Manager.ID, companyID)
	require.NoError(t, err)

	rejected, err := svc.leaveModel.GetLeaveRequestByID(request.ID)
	require.NoError(t, err)
	assert.Equal(t, "rejected", rejected.Status)

	balanceAfter, err := svc.leaveModel.GetLeaveBalance(fixtures.Employee.ID, leaveType.ID, 2026, companyID)
	require.NoError(t, err)
	assert.Less(t, balanceAfter.Pending, pendingBefore)
}

func TestLeaveService_CancelWorkflow(t *testing.T) {
	db, cleanup := testutil.SetupTestDB(t)
	defer cleanup()

	fixtures, err := testutil.CreateTestFixtures(db)
	require.NoError(t, err)

	companyID := fixtures.CompanyID

	leaveModel, err := models.InitLeaveModel(db)
	require.NoError(t, err)

	eventBus := newTestEventBus()
	svc := NewLeaveService(&leaveModel, db, eventBus)

	leaveType, err := svc.CreateLeaveType(context.Background(), models.LeaveType{
		Name:        "Personal Leave",
		AnnualLimit: 5,
		Description: "Personal time off",
	}, companyID)
	require.NoError(t, err)

	_, err = db.Insert(models.LeaveBalancesTable).Rows(map[string]interface{}{
		"id":              "balance-003",
		"employee_id":     fixtures.Employee.ID,
		"leave_type_id":   leaveType.ID,
		"year":            2026,
		"total_available": 5,
		"used":            0,
		"pending":         0,
		"as_of_date":      "2026-01-01",
		"company_id":      companyID,
	}).Executor().Exec()
	require.NoError(t, err)

	request, err := svc.CreateLeaveRequest(
		context.Background(),
		fixtures.Employee.ID,
		leaveType.ID,
		time.Date(2026, 4, 20, 0, 0, 0, 0, time.UTC),
		time.Date(2026, 4, 20, 0, 0, 0, 0, time.UTC),
		"Personal matter",
		"",
		companyID,
	)
	require.NoError(t, err)

	err = svc.CancelLeaveRequest(context.Background(), request.ID, fixtures.Employee.ID, companyID)
	require.NoError(t, err)

	canceled, err := svc.leaveModel.GetLeaveRequestByID(request.ID)
	require.NoError(t, err)
	assert.Equal(t, "canceled", canceled.Status)
}

func TestLeaveService_CancelByDifferentEmployee(t *testing.T) {
	db, cleanup := testutil.SetupTestDB(t)
	defer cleanup()

	fixtures, err := testutil.CreateTestFixtures(db)
	require.NoError(t, err)

	companyID := fixtures.CompanyID

	leaveModel, err := models.InitLeaveModel(db)
	require.NoError(t, err)

	eventBus := newTestEventBus()
	svc := NewLeaveService(&leaveModel, db, eventBus)

	leaveType, err := svc.CreateLeaveType(context.Background(), models.LeaveType{
		Name:        "Casual Leave",
		AnnualLimit: 5,
	}, companyID)
	require.NoError(t, err)

	_, err = db.Insert(models.LeaveBalancesTable).Rows(map[string]interface{}{
		"id":              "balance-004",
		"employee_id":     fixtures.Employee.ID,
		"leave_type_id":   leaveType.ID,
		"year":            2026,
		"total_available": 5,
		"used":            0,
		"pending":         0,
		"as_of_date":      "2026-01-01",
		"company_id":      companyID,
	}).Executor().Exec()
	require.NoError(t, err)

	request, err := svc.CreateLeaveRequest(
		context.Background(),
		fixtures.Employee.ID,
		leaveType.ID,
		time.Date(2026, 4, 22, 0, 0, 0, 0, time.UTC),
		time.Date(2026, 4, 22, 0, 0, 0, 0, time.UTC),
		"Test",
		"",
		companyID,
	)
	require.NoError(t, err)

	err = svc.CancelLeaveRequest(context.Background(), request.ID, fixtures.Manager.ID, companyID)
	assert.Error(t, err)
	assert.Contains(t, err.Error(), "cannot cancel another employee")
}

func TestLeaveService_InsufficientBalance(t *testing.T) {
	db, cleanup := testutil.SetupTestDB(t)
	defer cleanup()

	fixtures, err := testutil.CreateTestFixtures(db)
	require.NoError(t, err)

	companyID := fixtures.CompanyID

	leaveModel, err := models.InitLeaveModel(db)
	require.NoError(t, err)

	eventBus := newTestEventBus()
	svc := NewLeaveService(&leaveModel, db, eventBus)

	leaveType, err := svc.CreateLeaveType(context.Background(), models.LeaveType{
		Name:        "Limited Leave",
		AnnualLimit: 2,
	}, companyID)
	require.NoError(t, err)

	_, err = db.Insert(models.LeaveBalancesTable).Rows(map[string]interface{}{
		"id":              "balance-005",
		"employee_id":     fixtures.Employee.ID,
		"leave_type_id":   leaveType.ID,
		"year":            2026,
		"total_available": 2,
		"used":            0,
		"pending":         0,
		"as_of_date":      "2026-01-01",
		"company_id":      companyID,
	}).Executor().Exec()
	require.NoError(t, err)

	_, err = svc.CreateLeaveRequest(
		context.Background(),
		fixtures.Employee.ID,
		leaveType.ID,
		time.Date(2026, 4, 25, 0, 0, 0, 0, time.UTC),
		time.Date(2026, 4, 30, 0, 0, 0, 0, time.UTC),
		"Too many days",
		"",
		companyID,
	)
	assert.Error(t, err)
	assert.Contains(t, err.Error(), "insufficient")
}

func TestLeaveService_EndDateBeforeStartDate(t *testing.T) {
	db, cleanup := testutil.SetupTestDB(t)
	defer cleanup()

	fixtures, err := testutil.CreateTestFixtures(db)
	require.NoError(t, err)

	companyID := fixtures.CompanyID

	leaveModel, err := models.InitLeaveModel(db)
	require.NoError(t, err)

	eventBus := newTestEventBus()
	svc := NewLeaveService(&leaveModel, db, eventBus)

	leaveType, err := svc.CreateLeaveType(context.Background(), models.LeaveType{
		Name:        "Test Leave",
		AnnualLimit: 10,
	}, companyID)
	require.NoError(t, err)

	_, err = db.Insert(models.LeaveBalancesTable).Rows(map[string]interface{}{
		"id":              "balance-006",
		"employee_id":     fixtures.Employee.ID,
		"leave_type_id":   leaveType.ID,
		"year":            2026,
		"total_available": 10,
		"used":            0,
		"pending":         0,
		"as_of_date":      "2026-01-01",
		"company_id":      companyID,
	}).Executor().Exec()
	require.NoError(t, err)

	_, err = svc.CreateLeaveRequest(
		context.Background(),
		fixtures.Employee.ID,
		leaveType.ID,
		time.Date(2026, 4, 30, 0, 0, 0, 0, time.UTC),
		time.Date(2026, 4, 25, 0, 0, 0, 0, time.UTC),
		"Invalid dates",
		"",
		companyID,
	)
	assert.Error(t, err)
	assert.Contains(t, err.Error(), "end date must be after start date")
}

func TestLeaveService_ApproveNonPendingRequest(t *testing.T) {
	db, cleanup := testutil.SetupTestDB(t)
	defer cleanup()

	fixtures, err := testutil.CreateTestFixtures(db)
	require.NoError(t, err)

	companyID := fixtures.CompanyID

	leaveModel, err := models.InitLeaveModel(db)
	require.NoError(t, err)

	eventBus := newTestEventBus()
	svc := NewLeaveService(&leaveModel, db, eventBus)

	leaveType, err := svc.CreateLeaveType(context.Background(), models.LeaveType{
		Name:        "Test Leave 2",
		AnnualLimit: 10,
	}, companyID)
	require.NoError(t, err)

	_, err = db.Insert(models.LeaveBalancesTable).Rows(map[string]interface{}{
		"id":              "balance-007",
		"employee_id":     fixtures.Employee.ID,
		"leave_type_id":   leaveType.ID,
		"year":            2026,
		"total_available": 10,
		"used":            0,
		"pending":         0,
		"as_of_date":      "2026-01-01",
		"company_id":      companyID,
	}).Executor().Exec()
	require.NoError(t, err)

	request, err := svc.CreateLeaveRequest(
		context.Background(),
		fixtures.Employee.ID,
		leaveType.ID,
		time.Date(2026, 5, 1, 0, 0, 0, 0, time.UTC),
		time.Date(2026, 5, 2, 0, 0, 0, 0, time.UTC),
		"Test",
		"",
		companyID,
	)
	require.NoError(t, err)

	err = svc.ApproveLeaveRequest(context.Background(), request.ID, fixtures.Manager.ID, companyID)
	require.NoError(t, err)

	err = svc.ApproveLeaveRequest(context.Background(), request.ID, fixtures.Manager.ID, companyID)
	assert.Error(t, err)
	assert.Contains(t, err.Error(), "not in pending state")
}

func TestLeaveService_RejectNonPendingRequest(t *testing.T) {
	db, cleanup := testutil.SetupTestDB(t)
	defer cleanup()

	fixtures, err := testutil.CreateTestFixtures(db)
	require.NoError(t, err)

	companyID := fixtures.CompanyID

	leaveModel, err := models.InitLeaveModel(db)
	require.NoError(t, err)

	eventBus := newTestEventBus()
	svc := NewLeaveService(&leaveModel, db, eventBus)

	leaveType, err := svc.CreateLeaveType(context.Background(), models.LeaveType{
		Name:        "Test Leave 3",
		AnnualLimit: 10,
	}, companyID)
	require.NoError(t, err)

	_, err = db.Insert(models.LeaveBalancesTable).Rows(map[string]interface{}{
		"id":              "balance-008",
		"employee_id":     fixtures.Employee.ID,
		"leave_type_id":   leaveType.ID,
		"year":            2026,
		"total_available": 10,
		"used":            0,
		"pending":         0,
		"as_of_date":      "2026-01-01",
		"company_id":      companyID,
	}).Executor().Exec()
	require.NoError(t, err)

	request, err := svc.CreateLeaveRequest(
		context.Background(),
		fixtures.Employee.ID,
		leaveType.ID,
		time.Date(2026, 5, 5, 0, 0, 0, 0, time.UTC),
		time.Date(2026, 5, 6, 0, 0, 0, 0, time.UTC),
		"Test",
		"",
		companyID,
	)
	require.NoError(t, err)

	err = svc.RejectLeaveRequest(context.Background(), request.ID, fixtures.Manager.ID, companyID)
	require.NoError(t, err)

	err = svc.RejectLeaveRequest(context.Background(), request.ID, fixtures.Manager.ID, companyID)
	assert.Error(t, err)
	assert.Contains(t, err.Error(), "not in pending state")
}

func TestLeaveService_GetLeaveBalances(t *testing.T) {
	db, cleanup := testutil.SetupTestDB(t)
	defer cleanup()

	fixtures, err := testutil.CreateTestFixtures(db)
	require.NoError(t, err)

	companyID := fixtures.CompanyID

	leaveModel, err := models.InitLeaveModel(db)
	require.NoError(t, err)

	leaveType := createLeaveType(t, db, "Test Balance", 15, companyID)
	createLeaveBalance(t, db, fixtures.Employee.ID, leaveType.ID, companyID, 15)

	eventBus := newTestEventBus()
	svc := NewLeaveService(&leaveModel, db, eventBus)

	balances, err := svc.GetLeaveBalances(context.Background(), fixtures.Employee.ID, 2026, companyID)
	require.NoError(t, err)
	assert.NotEmpty(t, balances)
}

func TestLeaveService_UpdateLeaveType(t *testing.T) {
	db, cleanup := testutil.SetupTestDB(t)
	defer cleanup()

	fixtures, err := testutil.CreateTestFixtures(db)
	require.NoError(t, err)

	companyID := fixtures.CompanyID

	leaveModel, err := models.InitLeaveModel(db)
	require.NoError(t, err)

	eventBus := newTestEventBus()
	svc := NewLeaveService(&leaveModel, db, eventBus)

	leaveType, err := svc.CreateLeaveType(context.Background(), models.LeaveType{
		Name:        "Update Test",
		AnnualLimit: 15,
		Description: "Original description",
	}, companyID)
	require.NoError(t, err)

	err = svc.UpdateLeaveType(context.Background(), leaveType.ID, map[string]interface{}{
		"name":         "Updated Name",
		"annual_limit": 20,
	}, companyID)
	require.NoError(t, err)

	updated, err := leaveModel.GetLeaveTypeByID(leaveType.ID, companyID)
	require.NoError(t, err)
	assert.Equal(t, "Updated Name", updated.Name)
}

func TestLeaveService_DeleteLeaveType(t *testing.T) {
	db, cleanup := testutil.SetupTestDB(t)
	defer cleanup()

	fixtures, err := testutil.CreateTestFixtures(db)
	require.NoError(t, err)

	companyID := fixtures.CompanyID

	leaveModel, err := models.InitLeaveModel(db)
	require.NoError(t, err)

	eventBus := newTestEventBus()
	svc := NewLeaveService(&leaveModel, db, eventBus)

	leaveType, err := svc.CreateLeaveType(context.Background(), models.LeaveType{
		Name:        "Delete Test",
		AnnualLimit: 10,
	}, companyID)
	require.NoError(t, err)

	err = svc.DeleteLeaveType(context.Background(), leaveType.ID, companyID)
	require.NoError(t, err)

	_, err = leaveModel.GetLeaveTypeByID(leaveType.ID, companyID)
	assert.Error(t, err)
}

func TestLeaveService_GetPendingForManager(t *testing.T) {
	db, cleanup := testutil.SetupTestDB(t)
	defer cleanup()

	fixtures, err := testutil.CreateTestFixtures(db)
	require.NoError(t, err)

	companyID := fixtures.CompanyID

	_, err = db.Update(models.UserTable).
		Set(goqu.Record{"manager_id": fixtures.Manager.ID}).
		Where(goqu.Ex{"id": fixtures.Employee.ID}).
		Executor().Exec()
	require.NoError(t, err)

	leaveModel, err := models.InitLeaveModel(db)
	require.NoError(t, err)

	eventBus := newTestEventBus()
	svc := NewLeaveService(&leaveModel, db, eventBus)

	leaveType := createLeaveType(t, db, "Manager Test", 10, companyID)
	createLeaveBalance(t, db, fixtures.Employee.ID, leaveType.ID, companyID, 10)

	_, err = svc.CreateLeaveRequest(
		context.Background(),
		fixtures.Employee.ID,
		leaveType.ID,
		time.Date(2026, 6, 1, 0, 0, 0, 0, time.UTC),
		time.Date(2026, 6, 2, 0, 0, 0, 0, time.UTC),
		"Manager test",
		"",
		companyID,
	)
	require.NoError(t, err)

	pending, err := svc.GetPendingLeaveRequestsForManager(context.Background(), fixtures.Manager.ID, companyID)
	require.NoError(t, err)
	assert.NotEmpty(t, pending)
}

func TestLeaveService_GetLeaveRequestsByEmployee(t *testing.T) {
	db, cleanup := testutil.SetupTestDB(t)
	defer cleanup()

	fixtures, err := testutil.CreateTestFixtures(db)
	require.NoError(t, err)

	companyID := fixtures.CompanyID

	leaveModel, err := models.InitLeaveModel(db)
	require.NoError(t, err)

	eventBus := newTestEventBus()
	svc := NewLeaveService(&leaveModel, db, eventBus)

	leaveType, err := svc.CreateLeaveType(context.Background(), models.LeaveType{
		Name:        "Employee Requests Test",
		AnnualLimit: 10,
	}, companyID)
	require.NoError(t, err)

	_, err = db.Insert(models.LeaveBalancesTable).Rows(map[string]interface{}{
		"id":              "balance-emp-001",
		"employee_id":     fixtures.Employee.ID,
		"leave_type_id":   leaveType.ID,
		"year":            2026,
		"total_available": 10,
		"used":            0,
		"pending":         0,
		"as_of_date":      "2026-01-01",
		"company_id":      companyID,
	}).Executor().Exec()
	require.NoError(t, err)

	_, err = svc.CreateLeaveRequest(
		context.Background(),
		fixtures.Employee.ID,
		leaveType.ID,
		time.Date(2026, 6, 10, 0, 0, 0, 0, time.UTC),
		time.Date(2026, 6, 10, 0, 0, 0, 0, time.UTC),
		"My leave",
		"",
		companyID,
	)
	require.NoError(t, err)

	requests, err := svc.GetLeaveRequestsByEmployee(context.Background(), fixtures.Employee.ID, companyID)
	require.NoError(t, err)
	assert.NotEmpty(t, requests)
}
