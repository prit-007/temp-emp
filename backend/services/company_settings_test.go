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

func TestCompanySettingsService_CreateSettings(t *testing.T) {
	db, cleanup := testutil.SetupTestDB(t)
	defer cleanup()

	fixtures, err := testutil.CreateTestFixtures(db)
	require.NoError(t, err)

	settingsModel, _ := models.InitCompanySettingsModel(db)
	shiftModel, _ := models.InitShiftModel(db)
	overtimeModel, _ := models.InitOvertimeModel(db)
	branchModel, _ := models.InitBranchModel(db)
	orgUnitModel, _ := models.InitOrgUnitModel(db)

	svc := services.NewCompanySettingsService(&settingsModel, &shiftModel, &overtimeModel, &branchModel, &orgUnitModel, db)

	settings, err := svc.CreateSettings(context.Background(), models.CompanySettings{
		CompanyID:   fixtures.CompanyID,
		Industry:    "manufacturing",
		CompanySize: "medium",
		Timezone:    "America/New_York",
		Currency:    "USD",
	})
	require.NoError(t, err)
	assert.Equal(t, "manufacturing", settings.Industry)
}

func TestCompanySettingsService_GetSettings(t *testing.T) {
	db, cleanup := testutil.SetupTestDB(t)
	defer cleanup()

	fixtures, err := testutil.CreateTestFixtures(db)
	require.NoError(t, err)

	settingsModel, _ := models.InitCompanySettingsModel(db)
	shiftModel, _ := models.InitShiftModel(db)
	overtimeModel, _ := models.InitOvertimeModel(db)
	branchModel, _ := models.InitBranchModel(db)
	orgUnitModel, _ := models.InitOrgUnitModel(db)

	svc := services.NewCompanySettingsService(&settingsModel, &shiftModel, &overtimeModel, &branchModel, &orgUnitModel, db)

	_, err = svc.CreateSettings(context.Background(), models.CompanySettings{
		CompanyID: fixtures.CompanyID,
		Industry:  "healthcare",
	})
	require.NoError(t, err)

	settings, err := svc.GetSettings(context.Background(), fixtures.CompanyID)
	require.NoError(t, err)
	assert.Equal(t, "healthcare", settings.Industry)
}

func TestCompanySettingsService_UpdateSettings(t *testing.T) {
	db, cleanup := testutil.SetupTestDB(t)
	defer cleanup()

	fixtures, err := testutil.CreateTestFixtures(db)
	require.NoError(t, err)

	settingsModel, _ := models.InitCompanySettingsModel(db)
	shiftModel, _ := models.InitShiftModel(db)
	overtimeModel, _ := models.InitOvertimeModel(db)
	branchModel, _ := models.InitBranchModel(db)
	orgUnitModel, _ := models.InitOrgUnitModel(db)

	svc := services.NewCompanySettingsService(&settingsModel, &shiftModel, &overtimeModel, &branchModel, &orgUnitModel, db)

	_, err = svc.CreateSettings(context.Background(), models.CompanySettings{
		CompanyID: fixtures.CompanyID,
		Industry:  "it",
	})
	require.NoError(t, err)

	err = svc.UpdateSettings(context.Background(), fixtures.CompanyID, map[string]interface{}{
		"industry": "retail",
		"currency": "EUR",
	})
	require.NoError(t, err)

	updated, err := svc.GetSettings(context.Background(), fixtures.CompanyID)
	require.NoError(t, err)
	assert.Equal(t, "retail", updated.Industry)
	assert.Equal(t, "EUR", updated.Currency)
}

func TestCompanySettingsService_CreateShift(t *testing.T) {
	db, cleanup := testutil.SetupTestDB(t)
	defer cleanup()

	fixtures, err := testutil.CreateTestFixtures(db)
	require.NoError(t, err)

	settingsModel, _ := models.InitCompanySettingsModel(db)
	shiftModel, _ := models.InitShiftModel(db)
	overtimeModel, _ := models.InitOvertimeModel(db)
	branchModel, _ := models.InitBranchModel(db)
	orgUnitModel, _ := models.InitOrgUnitModel(db)

	svc := services.NewCompanySettingsService(&settingsModel, &shiftModel, &overtimeModel, &branchModel, &orgUnitModel, db)

	shift, err := svc.CreateShift(context.Background(), models.Shift{
		CompanyID:      fixtures.CompanyID,
		Name:           "Morning",
		Code:           "M",
		StartTime:      "06:00",
		EndTime:        "14:00",
		GracePeriodMin: 10,
	})
	require.NoError(t, err)
	assert.Equal(t, "Morning", shift.Name)
	assert.True(t, shift.IsActive)
}

func TestCompanySettingsService_GetShifts(t *testing.T) {
	db, cleanup := testutil.SetupTestDB(t)
	defer cleanup()

	fixtures, err := testutil.CreateTestFixtures(db)
	require.NoError(t, err)

	settingsModel, _ := models.InitCompanySettingsModel(db)
	shiftModel, _ := models.InitShiftModel(db)
	overtimeModel, _ := models.InitOvertimeModel(db)
	branchModel, _ := models.InitBranchModel(db)
	orgUnitModel, _ := models.InitOrgUnitModel(db)

	svc := services.NewCompanySettingsService(&settingsModel, &shiftModel, &overtimeModel, &branchModel, &orgUnitModel, db)

	_, err = svc.CreateShift(context.Background(), models.Shift{
		CompanyID: fixtures.CompanyID, Name: "Morning", Code: "M", StartTime: "06:00", EndTime: "14:00",
	})
	require.NoError(t, err)
	_, err = svc.CreateShift(context.Background(), models.Shift{
		CompanyID: fixtures.CompanyID, Name: "Evening", Code: "E", StartTime: "14:00", EndTime: "22:00",
	})
	require.NoError(t, err)

	shifts, err := svc.GetShifts(context.Background(), fixtures.CompanyID)
	require.NoError(t, err)
	assert.Len(t, shifts, 2)
}

func TestCompanySettingsService_DeleteShift(t *testing.T) {
	db, cleanup := testutil.SetupTestDB(t)
	defer cleanup()

	fixtures, err := testutil.CreateTestFixtures(db)
	require.NoError(t, err)

	settingsModel, _ := models.InitCompanySettingsModel(db)
	shiftModel, _ := models.InitShiftModel(db)
	overtimeModel, _ := models.InitOvertimeModel(db)
	branchModel, _ := models.InitBranchModel(db)
	orgUnitModel, _ := models.InitOrgUnitModel(db)

	svc := services.NewCompanySettingsService(&settingsModel, &shiftModel, &overtimeModel, &branchModel, &orgUnitModel, db)

	shift, err := svc.CreateShift(context.Background(), models.Shift{
		CompanyID: fixtures.CompanyID, Name: "Night", Code: "N", StartTime: "22:00", EndTime: "06:00",
	})
	require.NoError(t, err)

	err = svc.DeleteShift(context.Background(), shift.ID)
	require.NoError(t, err)

	shifts, err := svc.GetShifts(context.Background(), fixtures.CompanyID)
	require.NoError(t, err)
	assert.Len(t, shifts, 0)
}

func TestCompanySettingsService_CreateOvertime(t *testing.T) {
	db, cleanup := testutil.SetupTestDB(t)
	defer cleanup()

	fixtures, err := testutil.CreateTestFixtures(db)
	require.NoError(t, err)

	settingsModel, _ := models.InitCompanySettingsModel(db)
	shiftModel, _ := models.InitShiftModel(db)
	overtimeModel, _ := models.InitOvertimeModel(db)
	branchModel, _ := models.InitBranchModel(db)
	orgUnitModel, _ := models.InitOrgUnitModel(db)

	svc := services.NewCompanySettingsService(&settingsModel, &shiftModel, &overtimeModel, &branchModel, &orgUnitModel, db)

	record, err := svc.CreateOvertime(context.Background(), models.OvertimeRecord{
		EmployeeID:     fixtures.Employee.ID,
		CompanyID:      fixtures.CompanyID,
		Hours:          3.5,
		Type:           "regular",
		RateMultiplier: 1.5,
	})
	require.NoError(t, err)
	assert.Equal(t, 3.5, record.Hours)
	assert.Equal(t, "pending", record.Status)
}

func TestCompanySettingsService_ApproveOvertime(t *testing.T) {
	db, cleanup := testutil.SetupTestDB(t)
	defer cleanup()

	fixtures, err := testutil.CreateTestFixtures(db)
	require.NoError(t, err)

	settingsModel, _ := models.InitCompanySettingsModel(db)
	shiftModel, _ := models.InitShiftModel(db)
	overtimeModel, _ := models.InitOvertimeModel(db)
	branchModel, _ := models.InitBranchModel(db)
	orgUnitModel, _ := models.InitOrgUnitModel(db)

	svc := services.NewCompanySettingsService(&settingsModel, &shiftModel, &overtimeModel, &branchModel, &orgUnitModel, db)

	record, err := svc.CreateOvertime(context.Background(), models.OvertimeRecord{
		EmployeeID: fixtures.Employee.ID, CompanyID: fixtures.CompanyID, Hours: 2,
	})
	require.NoError(t, err)

	err = svc.ApproveOvertime(context.Background(), record.ID, fixtures.Manager.ID)
	require.NoError(t, err)

	records, err := svc.GetPendingOvertime(context.Background(), fixtures.CompanyID)
	require.NoError(t, err)
	assert.Len(t, records, 0)
}

func TestCompanySettingsService_CreateBranch(t *testing.T) {
	db, cleanup := testutil.SetupTestDB(t)
	defer cleanup()

	fixtures, err := testutil.CreateTestFixtures(db)
	require.NoError(t, err)

	settingsModel, _ := models.InitCompanySettingsModel(db)
	shiftModel, _ := models.InitShiftModel(db)
	overtimeModel, _ := models.InitOvertimeModel(db)
	branchModel, _ := models.InitBranchModel(db)
	orgUnitModel, _ := models.InitOrgUnitModel(db)

	svc := services.NewCompanySettingsService(&settingsModel, &shiftModel, &overtimeModel, &branchModel, &orgUnitModel, db)

	branch, err := svc.CreateBranch(context.Background(), models.Branch{
		CompanyID:      fixtures.CompanyID,
		Name:           "HQ",
		Code:           "HQ",
		City:           "New York",
		IsHeadquarters: true,
	})
	require.NoError(t, err)
	assert.Equal(t, "HQ", branch.Name)
	assert.True(t, branch.IsHeadquarters)
}

func TestCompanySettingsService_GetBranches(t *testing.T) {
	db, cleanup := testutil.SetupTestDB(t)
	defer cleanup()

	fixtures, err := testutil.CreateTestFixtures(db)
	require.NoError(t, err)

	settingsModel, _ := models.InitCompanySettingsModel(db)
	shiftModel, _ := models.InitShiftModel(db)
	overtimeModel, _ := models.InitOvertimeModel(db)
	branchModel, _ := models.InitBranchModel(db)
	orgUnitModel, _ := models.InitOrgUnitModel(db)

	svc := services.NewCompanySettingsService(&settingsModel, &shiftModel, &overtimeModel, &branchModel, &orgUnitModel, db)

	_, err = svc.CreateBranch(context.Background(), models.Branch{
		CompanyID: fixtures.CompanyID, Name: "HQ", IsHeadquarters: true,
	})
	require.NoError(t, err)
	_, err = svc.CreateBranch(context.Background(), models.Branch{
		CompanyID: fixtures.CompanyID, Name: "Branch A",
	})
	require.NoError(t, err)

	branches, err := svc.GetBranches(context.Background(), fixtures.CompanyID)
	require.NoError(t, err)
	assert.Len(t, branches, 2)
}

func TestCompanySettingsService_CreateOrgUnit(t *testing.T) {
	db, cleanup := testutil.SetupTestDB(t)
	defer cleanup()

	fixtures, err := testutil.CreateTestFixtures(db)
	require.NoError(t, err)

	settingsModel, _ := models.InitCompanySettingsModel(db)
	shiftModel, _ := models.InitShiftModel(db)
	overtimeModel, _ := models.InitOvertimeModel(db)
	branchModel, _ := models.InitBranchModel(db)
	orgUnitModel, _ := models.InitOrgUnitModel(db)

	svc := services.NewCompanySettingsService(&settingsModel, &shiftModel, &overtimeModel, &branchModel, &orgUnitModel, db)

	unit, err := svc.CreateOrgUnit(context.Background(), models.OrgUnit{
		CompanyID: fixtures.CompanyID,
		Name:      "Engineering",
		UnitType:  "department",
	})
	require.NoError(t, err)
	assert.Equal(t, "Engineering", unit.Name)
	assert.Equal(t, "department", unit.UnitType)
}

func TestCompanySettingsService_GetOrgTree(t *testing.T) {
	db, cleanup := testutil.SetupTestDB(t)
	defer cleanup()

	fixtures, err := testutil.CreateTestFixtures(db)
	require.NoError(t, err)

	settingsModel, _ := models.InitCompanySettingsModel(db)
	shiftModel, _ := models.InitShiftModel(db)
	overtimeModel, _ := models.InitOvertimeModel(db)
	branchModel, _ := models.InitBranchModel(db)
	orgUnitModel, _ := models.InitOrgUnitModel(db)

	svc := services.NewCompanySettingsService(&settingsModel, &shiftModel, &overtimeModel, &branchModel, &orgUnitModel, db)

	_, err = svc.CreateOrgUnit(context.Background(), models.OrgUnit{
		CompanyID: fixtures.CompanyID, Name: "Engineering", UnitType: "department",
	})
	require.NoError(t, err)
	_, err = svc.CreateOrgUnit(context.Background(), models.OrgUnit{
		CompanyID: fixtures.CompanyID, Name: "Marketing", UnitType: "department",
	})
	require.NoError(t, err)

	units, err := svc.GetOrgTree(context.Background(), fixtures.CompanyID)
	require.NoError(t, err)
	assert.Len(t, units, 2)
}

func TestCompanySettingsService_GetIndustryDefaults(t *testing.T) {
	defaults := services.GetIndustryDefaults("manufacturing")
	assert.NotNil(t, defaults)

	shifts := defaults["shifts"].([]map[string]interface{})
	assert.Len(t, shifts, 3)
	assert.Equal(t, "Morning", shifts[0]["name"])
	assert.Equal(t, "Evening", shifts[1]["name"])
	assert.Equal(t, "Night", shifts[2]["name"])

	depts := defaults["departments"].([]string)
	assert.Contains(t, depts, "Production")
	assert.Contains(t, depts, "Quality Control")
}

func TestCompanySettingsService_GetIndustryDefaults_Fallback(t *testing.T) {
	defaults := services.GetIndustryDefaults("unknown_industry")
	assert.NotNil(t, defaults)

	shifts := defaults["shifts"].([]map[string]interface{})
	assert.Len(t, shifts, 1)
	assert.Equal(t, "General", shifts[0]["name"])
}

func TestCompanySettingsService_GetIndustryDefaults_AllIndustries(t *testing.T) {
	industries := []string{
		"it", "manufacturing", "healthcare", "retail",
		"construction", "education", "hospitality", "logistics",
	}

	for _, industry := range industries {
		t.Run(industry, func(t *testing.T) {
			defaults := services.GetIndustryDefaults(industry)
			assert.NotNil(t, defaults)
			assert.Contains(t, defaults, "shifts")
			assert.Contains(t, defaults, "departments")
			assert.Contains(t, defaults, "attendance_policy")
		})
	}
}
