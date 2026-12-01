package models_test

import (
	"database/sql"
	"testing"

	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"

	"github.com/employeepro/backend/models"
	"github.com/employeepro/backend/testutil"
)

func TestCompanySettingsModel_Create(t *testing.T) {
	db, cleanup := testutil.SetupTestDB(t)
	defer cleanup()

	fixtures, err := testutil.CreateTestFixtures(db)
	require.NoError(t, err)

	settingsModel, err := models.InitCompanySettingsModel(db)
	require.NoError(t, err)

	settings, err := settingsModel.Create(models.CompanySettings{
		CompanyID:       fixtures.CompanyID,
		Industry:        "manufacturing",
		CompanySize:     "medium",
		Timezone:        "America/New_York",
		Currency:        "USD",
		FiscalYearStart: "04-01",
		WeekStartDay:    "monday",
		DefaultLanguage: "en",
	})
	require.NoError(t, err)
	assert.Equal(t, "manufacturing", settings.Industry)
	assert.Equal(t, "medium", settings.CompanySize)
	assert.Equal(t, fixtures.CompanyID, settings.CompanyID)
}

func TestCompanySettingsModel_GetByCompanyID(t *testing.T) {
	db, cleanup := testutil.SetupTestDB(t)
	defer cleanup()

	fixtures, err := testutil.CreateTestFixtures(db)
	require.NoError(t, err)

	settingsModel, err := models.InitCompanySettingsModel(db)
	require.NoError(t, err)

	_, err = settingsModel.Create(models.CompanySettings{
		CompanyID: fixtures.CompanyID,
		Industry:  "it",
	})
	require.NoError(t, err)

	settings, err := settingsModel.GetByCompanyID(fixtures.CompanyID)
	require.NoError(t, err)
	assert.Equal(t, "it", settings.Industry)
}

func TestCompanySettingsModel_GetByCompanyID_NotFound(t *testing.T) {
	db, cleanup := testutil.SetupTestDB(t)
	defer cleanup()

	settingsModel, err := models.InitCompanySettingsModel(db)
	require.NoError(t, err)

	_, err = settingsModel.GetByCompanyID("nonexistent")
	assert.ErrorIs(t, err, sql.ErrNoRows)
}

func TestCompanySettingsModel_Update(t *testing.T) {
	db, cleanup := testutil.SetupTestDB(t)
	defer cleanup()

	fixtures, err := testutil.CreateTestFixtures(db)
	require.NoError(t, err)

	settingsModel, err := models.InitCompanySettingsModel(db)
	require.NoError(t, err)

	_, err = settingsModel.Create(models.CompanySettings{
		CompanyID: fixtures.CompanyID,
		Industry:  "it",
	})
	require.NoError(t, err)

	err = settingsModel.Update(fixtures.CompanyID, map[string]interface{}{
		"industry": "healthcare",
		"currency": "EUR",
	})
	require.NoError(t, err)

	updated, err := settingsModel.GetByCompanyID(fixtures.CompanyID)
	require.NoError(t, err)
	assert.Equal(t, "healthcare", updated.Industry)
	assert.Equal(t, "EUR", updated.Currency)
}

func TestShiftModel_Create(t *testing.T) {
	db, cleanup := testutil.SetupTestDB(t)
	defer cleanup()

	fixtures, err := testutil.CreateTestFixtures(db)
	require.NoError(t, err)

	shiftModel, err := models.InitShiftModel(db)
	require.NoError(t, err)

	shift, err := shiftModel.Create(models.Shift{
		CompanyID:      fixtures.CompanyID,
		Name:           "Morning Shift",
		Code:           "M",
		StartTime:      "06:00",
		EndTime:        "14:00",
		GracePeriodMin: 10,
		Color:          "#FF5722",
	})
	require.NoError(t, err)
	assert.NotEmpty(t, shift.ID)
	assert.Equal(t, "Morning Shift", shift.Name)
	assert.Equal(t, "M", shift.Code)
	assert.True(t, shift.IsActive)
}

func TestShiftModel_GetByCompany(t *testing.T) {
	db, cleanup := testutil.SetupTestDB(t)
	defer cleanup()

	fixtures, err := testutil.CreateTestFixtures(db)
	require.NoError(t, err)

	shiftModel, err := models.InitShiftModel(db)
	require.NoError(t, err)

	_, err = shiftModel.Create(models.Shift{
		CompanyID: fixtures.CompanyID, Name: "Morning", Code: "M", StartTime: "06:00", EndTime: "14:00",
	})
	require.NoError(t, err)
	_, err = shiftModel.Create(models.Shift{
		CompanyID: fixtures.CompanyID, Name: "Evening", Code: "E", StartTime: "14:00", EndTime: "22:00",
	})
	require.NoError(t, err)

	shifts, err := shiftModel.GetByCompany(fixtures.CompanyID)
	require.NoError(t, err)
	assert.Len(t, shifts, 2)
}

func TestShiftModel_Update(t *testing.T) {
	db, cleanup := testutil.SetupTestDB(t)
	defer cleanup()

	fixtures, err := testutil.CreateTestFixtures(db)
	require.NoError(t, err)

	shiftModel, err := models.InitShiftModel(db)
	require.NoError(t, err)

	shift, err := shiftModel.Create(models.Shift{
		CompanyID: fixtures.CompanyID, Name: "Morning", Code: "M", StartTime: "06:00", EndTime: "14:00",
	})
	require.NoError(t, err)

	err = shiftModel.Update(shift.ID, map[string]interface{}{
		"name":  "Early Morning",
		"color": "#4CAF50",
	})
	require.NoError(t, err)

	updated, err := shiftModel.GetByID(shift.ID)
	require.NoError(t, err)
	assert.Equal(t, "Early Morning", updated.Name)
	assert.Equal(t, "#4CAF50", updated.Color)
}

func TestShiftModel_Delete(t *testing.T) {
	db, cleanup := testutil.SetupTestDB(t)
	defer cleanup()

	fixtures, err := testutil.CreateTestFixtures(db)
	require.NoError(t, err)

	shiftModel, err := models.InitShiftModel(db)
	require.NoError(t, err)

	shift, err := shiftModel.Create(models.Shift{
		CompanyID: fixtures.CompanyID, Name: "Night", Code: "N", StartTime: "22:00", EndTime: "06:00",
	})
	require.NoError(t, err)

	err = shiftModel.Delete(shift.ID)
	require.NoError(t, err)

	updated, err := shiftModel.GetByID(shift.ID)
	require.NoError(t, err)
	assert.False(t, updated.IsActive)
}

func TestOvertimeModel_Create(t *testing.T) {
	db, cleanup := testutil.SetupTestDB(t)
	defer cleanup()

	fixtures, err := testutil.CreateTestFixtures(db)
	require.NoError(t, err)

	overtimeModel, err := models.InitOvertimeModel(db)
	require.NoError(t, err)

	record, err := overtimeModel.Create(models.OvertimeRecord{
		EmployeeID:     fixtures.Employee.ID,
		CompanyID:      fixtures.CompanyID,
		Hours:          3.5,
		Type:           "regular",
		RateMultiplier: 1.5,
		Notes:          "Extra work on project deadline",
	})
	require.NoError(t, err)
	assert.NotEmpty(t, record.ID)
	assert.Equal(t, 3.5, record.Hours)
	assert.Equal(t, "pending", record.Status)
}

func TestOvertimeModel_GetByEmployee(t *testing.T) {
	db, cleanup := testutil.SetupTestDB(t)
	defer cleanup()

	fixtures, err := testutil.CreateTestFixtures(db)
	require.NoError(t, err)

	overtimeModel, err := models.InitOvertimeModel(db)
	require.NoError(t, err)

	_, err = overtimeModel.Create(models.OvertimeRecord{
		EmployeeID: fixtures.Employee.ID, CompanyID: fixtures.CompanyID, Hours: 2,
	})
	require.NoError(t, err)
	_, err = overtimeModel.Create(models.OvertimeRecord{
		EmployeeID: fixtures.Employee.ID, CompanyID: fixtures.CompanyID, Hours: 1.5,
	})
	require.NoError(t, err)

	records, err := overtimeModel.GetByEmployee(fixtures.Employee.ID, "2020-01-01", "2030-12-31")
	require.NoError(t, err)
	assert.Len(t, records, 2)
}

func TestOvertimeModel_GetPendingByCompany(t *testing.T) {
	db, cleanup := testutil.SetupTestDB(t)
	defer cleanup()

	fixtures, err := testutil.CreateTestFixtures(db)
	require.NoError(t, err)

	overtimeModel, err := models.InitOvertimeModel(db)
	require.NoError(t, err)

	_, err = overtimeModel.Create(models.OvertimeRecord{
		EmployeeID: fixtures.Employee.ID, CompanyID: fixtures.CompanyID, Hours: 2,
	})
	require.NoError(t, err)

	records, err := overtimeModel.GetPendingByCompany(fixtures.CompanyID)
	require.NoError(t, err)
	assert.Len(t, records, 1)
	assert.Equal(t, "pending", records[0].Status)
}

func TestOvertimeModel_Approve(t *testing.T) {
	db, cleanup := testutil.SetupTestDB(t)
	defer cleanup()

	fixtures, err := testutil.CreateTestFixtures(db)
	require.NoError(t, err)

	overtimeModel, err := models.InitOvertimeModel(db)
	require.NoError(t, err)

	record, err := overtimeModel.Create(models.OvertimeRecord{
		EmployeeID: fixtures.Employee.ID, CompanyID: fixtures.CompanyID, Hours: 2,
	})
	require.NoError(t, err)

	err = overtimeModel.Approve(record.ID, fixtures.Manager.ID)
	require.NoError(t, err)
}

func TestOvertimeModel_Reject(t *testing.T) {
	db, cleanup := testutil.SetupTestDB(t)
	defer cleanup()

	fixtures, err := testutil.CreateTestFixtures(db)
	require.NoError(t, err)

	overtimeModel, err := models.InitOvertimeModel(db)
	require.NoError(t, err)

	record, err := overtimeModel.Create(models.OvertimeRecord{
		EmployeeID: fixtures.Employee.ID, CompanyID: fixtures.CompanyID, Hours: 2,
	})
	require.NoError(t, err)

	err = overtimeModel.Reject(record.ID)
	require.NoError(t, err)
}

func TestBranchModel_Create(t *testing.T) {
	db, cleanup := testutil.SetupTestDB(t)
	defer cleanup()

	fixtures, err := testutil.CreateTestFixtures(db)
	require.NoError(t, err)

	branchModel, err := models.InitBranchModel(db)
	require.NoError(t, err)

	branch, err := branchModel.Create(models.Branch{
		CompanyID:      fixtures.CompanyID,
		Name:           "Downtown Office",
		Code:           "DT",
		City:           "New York",
		State:          "NY",
		Country:        "US",
		RadiusMeters:   150,
		IsHeadquarters: true,
	})
	require.NoError(t, err)
	assert.NotEmpty(t, branch.ID)
	assert.Equal(t, "Downtown Office", branch.Name)
	assert.True(t, branch.IsHeadquarters)
	assert.True(t, branch.IsActive)
}

func TestBranchModel_GetByCompany(t *testing.T) {
	db, cleanup := testutil.SetupTestDB(t)
	defer cleanup()

	fixtures, err := testutil.CreateTestFixtures(db)
	require.NoError(t, err)

	branchModel, err := models.InitBranchModel(db)
	require.NoError(t, err)

	_, err = branchModel.Create(models.Branch{
		CompanyID: fixtures.CompanyID, Name: "HQ", Code: "HQ", IsHeadquarters: true,
	})
	require.NoError(t, err)
	_, err = branchModel.Create(models.Branch{
		CompanyID: fixtures.CompanyID, Name: "Branch A", Code: "BA",
	})
	require.NoError(t, err)

	branches, err := branchModel.GetByCompany(fixtures.CompanyID)
	require.NoError(t, err)
	assert.Len(t, branches, 2)
	assert.True(t, branches[0].IsHeadquarters)
}

func TestBranchModel_Update(t *testing.T) {
	db, cleanup := testutil.SetupTestDB(t)
	defer cleanup()

	fixtures, err := testutil.CreateTestFixtures(db)
	require.NoError(t, err)

	branchModel, err := models.InitBranchModel(db)
	require.NoError(t, err)

	branch, err := branchModel.Create(models.Branch{
		CompanyID: fixtures.CompanyID, Name: "Old Name", Code: "ON",
	})
	require.NoError(t, err)

	err = branchModel.Update(branch.ID, map[string]interface{}{
		"name":  "New Name",
		"city":  "Boston",
		"state": "MA",
	})
	require.NoError(t, err)

	updated, err := branchModel.GetByID(branch.ID)
	require.NoError(t, err)
	assert.Equal(t, "New Name", updated.Name)
	assert.Equal(t, "Boston", updated.City)
}

func TestBranchModel_Delete(t *testing.T) {
	db, cleanup := testutil.SetupTestDB(t)
	defer cleanup()

	fixtures, err := testutil.CreateTestFixtures(db)
	require.NoError(t, err)

	branchModel, err := models.InitBranchModel(db)
	require.NoError(t, err)

	branch, err := branchModel.Create(models.Branch{
		CompanyID: fixtures.CompanyID, Name: "ToDelete", Code: "TD",
	})
	require.NoError(t, err)

	err = branchModel.Delete(branch.ID)
	require.NoError(t, err)

	updated, err := branchModel.GetByID(branch.ID)
	require.NoError(t, err)
	assert.False(t, updated.IsActive)
}

func TestOrgUnitModel_Create(t *testing.T) {
	db, cleanup := testutil.SetupTestDB(t)
	defer cleanup()

	fixtures, err := testutil.CreateTestFixtures(db)
	require.NoError(t, err)

	orgUnitModel, err := models.InitOrgUnitModel(db)
	require.NoError(t, err)

	unit, err := orgUnitModel.Create(models.OrgUnit{
		CompanyID:   fixtures.CompanyID,
		Name:        "Engineering",
		UnitType:    "department",
		Description: "Software development team",
	})
	require.NoError(t, err)
	assert.NotEmpty(t, unit.ID)
	assert.Equal(t, "Engineering", unit.Name)
	assert.Equal(t, "department", unit.UnitType)
}

func TestOrgUnitModel_CreateWithParent(t *testing.T) {
	db, cleanup := testutil.SetupTestDB(t)
	defer cleanup()

	fixtures, err := testutil.CreateTestFixtures(db)
	require.NoError(t, err)

	orgUnitModel, err := models.InitOrgUnitModel(db)
	require.NoError(t, err)

	parent, err := orgUnitModel.Create(models.OrgUnit{
		CompanyID: fixtures.CompanyID, Name: "Technology", UnitType: "division",
	})
	require.NoError(t, err)

	parentID := parent.ID
	child, err := orgUnitModel.Create(models.OrgUnit{
		CompanyID: fixtures.CompanyID,
		Name:      "Backend",
		ParentID:  &parentID,
		UnitType:  "department",
	})
	require.NoError(t, err)
	assert.Equal(t, &parentID, child.ParentID)
}

func TestOrgUnitModel_GetTreeByCompany(t *testing.T) {
	db, cleanup := testutil.SetupTestDB(t)
	defer cleanup()

	fixtures, err := testutil.CreateTestFixtures(db)
	require.NoError(t, err)

	orgUnitModel, err := models.InitOrgUnitModel(db)
	require.NoError(t, err)

	_, err = orgUnitModel.Create(models.OrgUnit{
		CompanyID: fixtures.CompanyID, Name: "Engineering", UnitType: "department",
	})
	require.NoError(t, err)
	_, err = orgUnitModel.Create(models.OrgUnit{
		CompanyID: fixtures.CompanyID, Name: "Marketing", UnitType: "department",
	})
	require.NoError(t, err)
	_, err = orgUnitModel.Create(models.OrgUnit{
		CompanyID: fixtures.CompanyID, Name: "Finance", UnitType: "department",
	})
	require.NoError(t, err)

	units, err := orgUnitModel.GetTreeByCompany(fixtures.CompanyID)
	require.NoError(t, err)
	assert.Len(t, units, 3)
}

func TestOrgUnitModel_Update(t *testing.T) {
	db, cleanup := testutil.SetupTestDB(t)
	defer cleanup()

	fixtures, err := testutil.CreateTestFixtures(db)
	require.NoError(t, err)

	orgUnitModel, err := models.InitOrgUnitModel(db)
	require.NoError(t, err)

	unit, err := orgUnitModel.Create(models.OrgUnit{
		CompanyID: fixtures.CompanyID, Name: "Old Name", UnitType: "department",
	})
	require.NoError(t, err)

	err = orgUnitModel.Update(unit.ID, map[string]interface{}{
		"name":        "New Name",
		"description": "Updated description",
	})
	require.NoError(t, err)

	updated, err := orgUnitModel.GetByID(unit.ID)
	require.NoError(t, err)
	assert.Equal(t, "New Name", updated.Name)
	assert.Equal(t, "Updated description", updated.Description)
}

func TestOrgUnitModel_Delete(t *testing.T) {
	db, cleanup := testutil.SetupTestDB(t)
	defer cleanup()

	fixtures, err := testutil.CreateTestFixtures(db)
	require.NoError(t, err)

	orgUnitModel, err := models.InitOrgUnitModel(db)
	require.NoError(t, err)

	unit, err := orgUnitModel.Create(models.OrgUnit{
		CompanyID: fixtures.CompanyID, Name: "ToDelete", UnitType: "department",
	})
	require.NoError(t, err)

	err = orgUnitModel.Delete(unit.ID)
	require.NoError(t, err)

	_, err = orgUnitModel.GetByID(unit.ID)
	assert.ErrorIs(t, err, sql.ErrNoRows)
}
