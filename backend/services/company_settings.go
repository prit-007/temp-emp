package services

import (
	"context"
	"fmt"

	"github.com/doug-martin/goqu/v9"

	"github.com/employeepro/backend/models"
)

type CompanySettingsService struct {
	settingsModel *models.CompanySettingsModel
	shiftModel    *models.ShiftModel
	overtimeModel *models.OvertimeModel
	branchModel   *models.BranchModel
	orgUnitModel  *models.OrgUnitModel
	db            *goqu.Database
}

func NewCompanySettingsService(
	settingsModel *models.CompanySettingsModel,
	shiftModel *models.ShiftModel,
	overtimeModel *models.OvertimeModel,
	branchModel *models.BranchModel,
	orgUnitModel *models.OrgUnitModel,
	db *goqu.Database,
) *CompanySettingsService {
	return &CompanySettingsService{
		settingsModel: settingsModel,
		shiftModel:    shiftModel,
		overtimeModel: overtimeModel,
		branchModel:   branchModel,
		orgUnitModel:  orgUnitModel,
		db:            db,
	}
}

func (svc *CompanySettingsService) GetSettings(ctx context.Context, companyID string) (models.CompanySettings, error) {
	return svc.settingsModel.GetByCompanyID(companyID)
}

func (svc *CompanySettingsService) CreateSettings(ctx context.Context, settings models.CompanySettings) (models.CompanySettings, error) {
	return svc.settingsModel.Create(settings)
}

func (svc *CompanySettingsService) UpdateSettings(ctx context.Context, companyID string, updates map[string]interface{}) error {
	return svc.settingsModel.Update(companyID, updates)
}

func (svc *CompanySettingsService) CreateShift(ctx context.Context, shift models.Shift) (models.Shift, error) {
	return svc.shiftModel.Create(shift)
}

func (svc *CompanySettingsService) GetShifts(ctx context.Context, companyID string) ([]models.Shift, error) {
	return svc.shiftModel.GetByCompany(companyID)
}

func (svc *CompanySettingsService) UpdateShift(ctx context.Context, id string, updates map[string]interface{}) error {
	return svc.shiftModel.Update(id, updates)
}

func (svc *CompanySettingsService) DeleteShift(ctx context.Context, id string) error {
	return svc.shiftModel.Delete(id)
}

func (svc *CompanySettingsService) CreateOvertime(ctx context.Context, record models.OvertimeRecord) (models.OvertimeRecord, error) {
	return svc.overtimeModel.Create(record)
}

func (svc *CompanySettingsService) GetOvertimeByEmployee(ctx context.Context, employeeID, startDate, endDate string) ([]models.OvertimeRecord, error) {
	return svc.overtimeModel.GetByEmployee(employeeID, startDate, endDate)
}

func (svc *CompanySettingsService) GetPendingOvertime(ctx context.Context, companyID string) ([]models.OvertimeRecord, error) {
	return svc.overtimeModel.GetPendingByCompany(companyID)
}

func (svc *CompanySettingsService) ApproveOvertime(ctx context.Context, id, approvedBy string) error {
	return svc.overtimeModel.Approve(id, approvedBy)
}

func (svc *CompanySettingsService) RejectOvertime(ctx context.Context, id string) error {
	return svc.overtimeModel.Reject(id)
}

func (svc *CompanySettingsService) CreateBranch(ctx context.Context, branch models.Branch) (models.Branch, error) {
	return svc.branchModel.Create(branch)
}

func (svc *CompanySettingsService) GetBranches(ctx context.Context, companyID string) ([]models.Branch, error) {
	return svc.branchModel.GetByCompany(companyID)
}

func (svc *CompanySettingsService) UpdateBranch(ctx context.Context, id string, updates map[string]interface{}) error {
	return svc.branchModel.Update(id, updates)
}

func (svc *CompanySettingsService) DeleteBranch(ctx context.Context, id string) error {
	return svc.branchModel.Delete(id)
}

func (svc *CompanySettingsService) CreateOrgUnit(ctx context.Context, unit models.OrgUnit) (models.OrgUnit, error) {
	return svc.orgUnitModel.Create(unit)
}

func (svc *CompanySettingsService) GetOrgTree(ctx context.Context, companyID string) ([]models.OrgUnit, error) {
	return svc.orgUnitModel.GetTreeByCompany(companyID)
}

func (svc *CompanySettingsService) UpdateOrgUnit(ctx context.Context, id string, updates map[string]interface{}) error {
	return svc.orgUnitModel.Update(id, updates)
}

func (svc *CompanySettingsService) DeleteOrgUnit(ctx context.Context, id string) error {
	return svc.orgUnitModel.Delete(id)
}

func GetIndustryDefaults(industry string) map[string]interface{} {
	industries := map[string]map[string]interface{}{
		"it": {
			"shifts": []map[string]interface{}{
				{"name": "General", "code": "GEN", "start_time": "09:00", "end_time": "18:00", "grace_period_minutes": 15},
			},
			"departments": []string{"Engineering", "Product", "Design", "QA", "DevOps", "HR", "Finance"},
			"attendance_policy": map[string]interface{}{
				"work_days_per_week": 5,
				"hours_per_day":      8,
				"late_threshold_min": 15,
				"half_day_threshold": 4,
			},
		},
		"manufacturing": {
			"shifts": []map[string]interface{}{
				{"name": "Morning", "code": "M", "start_time": "06:00", "end_time": "14:00", "grace_period_minutes": 10},
				{"name": "Evening", "code": "E", "start_time": "14:00", "end_time": "22:00", "grace_period_minutes": 10},
				{"name": "Night", "code": "N", "start_time": "22:00", "end_time": "06:00", "grace_period_minutes": 10},
			},
			"departments": []string{"Production", "Quality Control", "Maintenance", "Warehouse", "Safety", "HR", "Finance"},
			"attendance_policy": map[string]interface{}{
				"work_days_per_week": 6,
				"hours_per_day":      8,
				"late_threshold_min": 10,
				"half_day_threshold": 4,
			},
		},
		"healthcare": {
			"shifts": []map[string]interface{}{
				{"name": "Day", "code": "D", "start_time": "07:00", "end_time": "19:00", "grace_period_minutes": 5},
				{"name": "Night", "code": "N", "start_time": "19:00", "end_time": "07:00", "grace_period_minutes": 5},
			},
			"departments": []string{"Medical", "Nursing", "Pharmacy", "Lab", "Administration", "Finance"},
			"attendance_policy": map[string]interface{}{
				"work_days_per_week": 5,
				"hours_per_day":      12,
				"late_threshold_min": 5,
				"half_day_threshold": 6,
			},
		},
		"retail": {
			"shifts": []map[string]interface{}{
				{"name": "Opening", "code": "OP", "start_time": "08:00", "end_time": "16:00", "grace_period_minutes": 10},
				{"name": "Closing", "code": "CL", "start_time": "14:00", "end_time": "22:00", "grace_period_minutes": 10},
			},
			"departments": []string{"Sales", "Inventory", "Customer Service", "Cashier", "Management", "HR"},
			"attendance_policy": map[string]interface{}{
				"work_days_per_week": 6,
				"hours_per_day":      8,
				"late_threshold_min": 10,
				"half_day_threshold": 4,
			},
		},
		"construction": {
			"shifts": []map[string]interface{}{
				{"name": "Day Shift", "code": "DS", "start_time": "07:00", "end_time": "17:00", "grace_period_minutes": 15},
			},
			"departments": []string{"Site", "Engineering", "Safety", "Procurement", "Admin", "Finance"},
			"attendance_policy": map[string]interface{}{
				"work_days_per_week": 6,
				"hours_per_day":      10,
				"late_threshold_min": 15,
				"half_day_threshold": 5,
			},
		},
		"education": {
			"shifts": []map[string]interface{}{
				{"name": "School Hours", "code": "SCH", "start_time": "08:00", "end_time": "16:00", "grace_period_minutes": 10},
			},
			"departments": []string{"Academic", "Administration", "Library", "Sports", "Finance", "HR"},
			"attendance_policy": map[string]interface{}{
				"work_days_per_week": 5,
				"hours_per_day":      8,
				"late_threshold_min": 10,
				"half_day_threshold": 4,
			},
		},
		"hospitality": {
			"shifts": []map[string]interface{}{
				{"name": "Morning", "code": "M", "start_time": "06:00", "end_time": "14:00", "grace_period_minutes": 10},
				{"name": "Afternoon", "code": "A", "start_time": "14:00", "end_time": "22:00", "grace_period_minutes": 10},
				{"name": "Night", "code": "N", "start_time": "22:00", "end_time": "06:00", "grace_period_minutes": 10},
			},
			"departments": []string{"Front Desk", "Housekeeping", "F&B", "Kitchen", "Management", "HR", "Finance"},
			"attendance_policy": map[string]interface{}{
				"work_days_per_week": 6,
				"hours_per_day":      8,
				"late_threshold_min": 10,
				"half_day_threshold": 4,
			},
		},
		"logistics": {
			"shifts": []map[string]interface{}{
				{"name": "Day", "code": "D", "start_time": "08:00", "end_time": "20:00", "grace_period_minutes": 15},
				{"name": "Night", "code": "N", "start_time": "20:00", "end_time": "08:00", "grace_period_minutes": 15},
			},
			"departments": []string{"Operations", "Fleet", "Warehouse", "Dispatch", "Admin", "Finance"},
			"attendance_policy": map[string]interface{}{
				"work_days_per_week": 6,
				"hours_per_day":      12,
				"late_threshold_min": 15,
				"half_day_threshold": 6,
			},
		},
	}

	if defaults, ok := industries[industry]; ok {
		return defaults
	}

	return industries["it"]
}

func (svc *CompanySettingsService) SetupCompanyDefaults(ctx context.Context, companyID, industry string) error {
	defaults := GetIndustryDefaults(industry)

	shifts, ok := defaults["shifts"].([]map[string]interface{})
	if ok {
		for _, s := range shifts {
			_, err := svc.shiftModel.Create(models.Shift{
				CompanyID:      companyID,
				Name:           s["name"].(string),
				Code:           s["code"].(string),
				StartTime:      s["start_time"].(string),
				EndTime:        s["end_time"].(string),
				GracePeriodMin: s["grace_period_minutes"].(int),
				Color:          "#3B82F6",
			})
			if err != nil {
				return fmt.Errorf("failed to create shift %s: %w", s["name"], err)
			}
		}
	}

	return nil
}
