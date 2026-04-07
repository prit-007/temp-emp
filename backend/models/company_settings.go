package models

import (
	"database/sql"
	"time"

	"github.com/doug-martin/goqu/v9"
	"github.com/rs/xid"
)

const CompanySettingsTable = "company_settings"
const ShiftsTable = "shifts"
const EmployeeShiftsTable = "employee_shifts"
const OvertimeRecordsTable = "overtime_records"
const BranchesTable = "branches"
const AttendancePoliciesTable = "attendance_policies"
const OrgUnitsTable = "org_units"

type CompanySettings struct {
	ID               string `json:"id"`
	CompanyID        string `json:"company_id" db:"company_id"`
	Industry         string `json:"industry" db:"industry"`
	CompanySize      string `json:"company_size" db:"company_size"`
	Timezone         string `json:"timezone" db:"timezone"`
	Currency         string `json:"currency" db:"currency"`
	FiscalYearStart  string `json:"fiscal_year_start" db:"fiscal_year_start"`
	WeekStartDay     string `json:"week_start_day" db:"week_start_day"`
	DefaultLanguage  string `json:"default_language" db:"default_language"`
	AttendancePolicy string `json:"attendance_policy,omitempty" db:"attendance_policy"`
	PayrollConfig    string `json:"payroll_config,omitempty" db:"payroll_config"`
	Features         string `json:"features,omitempty" db:"features"`
	GeofenceMode     string `json:"geofence_mode" db:"geofence_mode"`     // "strict", "warn", "disabled"
	GeofenceRadius   int    `json:"geofence_radius" db:"geofence_radius"` // meters, default 500
	CreatedAt        string `json:"created_at,omitempty" db:"created_at"`
	UpdatedAt        string `json:"updated_at,omitempty" db:"updated_at"`
}

type Shift struct {
	ID             string `json:"id"`
	CompanyID      string `json:"company_id" db:"company_id"`
	Name           string `json:"name" db:"name"`
	Code           string `json:"code" db:"code"`
	StartTime      string `json:"start_time" db:"start_time"`
	EndTime        string `json:"end_time" db:"end_time"`
	GracePeriodMin int    `json:"grace_period_minutes" db:"grace_period_minutes"`
	IsActive       bool   `json:"is_active" db:"is_active"`
	Color          string `json:"color" db:"color"`
	Description    string `json:"description,omitempty" db:"description"`
	CreatedAt      string `json:"created_at,omitempty" db:"created_at"`
	UpdatedAt      string `json:"updated_at,omitempty" db:"updated_at"`
}

type EmployeeShift struct {
	ID            string  `json:"id"`
	EmployeeID    string  `json:"employee_id" db:"employee_id"`
	ShiftID       string  `json:"shift_id" db:"shift_id"`
	EffectiveFrom string  `json:"effective_from" db:"effective_from"`
	EffectiveTo   *string `json:"effective_to,omitempty" db:"effective_to"`
	IsRecurring   bool    `json:"is_recurring" db:"is_recurring"`
	CreatedAt     string  `json:"created_at,omitempty" db:"created_at"`
}

type OvertimeRecord struct {
	ID             string  `json:"id"`
	EmployeeID     string  `json:"employee_id" db:"employee_id"`
	CompanyID      string  `json:"company_id" db:"company_id"`
	Date           string  `json:"date" db:"date"`
	Hours          float64 `json:"hours" db:"hours"`
	Type           string  `json:"type" db:"type"`
	RateMultiplier float64 `json:"rate_multiplier" db:"rate_multiplier"`
	ApprovedBy     *string `json:"approved_by,omitempty" db:"approved_by"`
	Status         string  `json:"status" db:"status"`
	Notes          string  `json:"notes,omitempty" db:"notes"`
	CreatedAt      string  `json:"created_at,omitempty" db:"created_at"`
	UpdatedAt      string  `json:"updated_at,omitempty" db:"updated_at"`
}

type Branch struct {
	ID             string  `json:"id"`
	CompanyID      string  `json:"company_id" db:"company_id"`
	Name           string  `json:"name" db:"name"`
	Code           string  `json:"code,omitempty" db:"code"`
	Address        string  `json:"address,omitempty" db:"address"`
	City           string  `json:"city,omitempty" db:"city"`
	State          string  `json:"state,omitempty" db:"state"`
	Country        string  `json:"country,omitempty" db:"country"`
	PostalCode     string  `json:"postal_code,omitempty" db:"postal_code"`
	Phone          string  `json:"phone,omitempty" db:"phone"`
	Email          string  `json:"email,omitempty" db:"email"`
	ManagerID      *string `json:"manager_id,omitempty" db:"manager_id"`
	Latitude       float64 `json:"latitude,omitempty" db:"latitude"`
	Longitude      float64 `json:"longitude,omitempty" db:"longitude"`
	RadiusMeters   float64 `json:"radius_meters" db:"radius_meters"`
	IsHeadquarters bool    `json:"is_headquarters" db:"is_headquarters"`
	IsActive       bool    `json:"is_active" db:"is_active"`
	CreatedAt      string  `json:"created_at,omitempty" db:"created_at"`
	UpdatedAt      string  `json:"updated_at,omitempty" db:"updated_at"`
}

type OrgUnit struct {
	ID          string  `json:"id"`
	CompanyID   string  `json:"company_id" db:"company_id"`
	Name        string  `json:"name" db:"name"`
	ParentID    *string `json:"parent_id,omitempty" db:"parent_id"`
	UnitType    string  `json:"unit_type" db:"unit_type"`
	ManagerID   *string `json:"manager_id,omitempty" db:"manager_id"`
	Description string  `json:"description,omitempty" db:"description"`
	CreatedAt   string  `json:"created_at,omitempty" db:"created_at"`
}

type AttendancePolicy struct {
	ID         string `json:"id"`
	CompanyID  string `json:"company_id" db:"company_id"`
	Name       string `json:"name" db:"name"`
	PolicyType string `json:"policy_type" db:"policy_type"`
	Rules      string `json:"rules" db:"rules"`
	IsActive   bool   `json:"is_active" db:"is_active"`
	CreatedAt  string `json:"created_at,omitempty" db:"created_at"`
}

type CompanySettingsModel struct {
	db *goqu.Database
}

func InitCompanySettingsModel(goqu *goqu.Database) (CompanySettingsModel, error) {
	return CompanySettingsModel{db: goqu}, nil
}

func (model *CompanySettingsModel) GetByCompanyID(companyID string) (CompanySettings, error) {
	settings := CompanySettings{}
	found, err := model.db.From(CompanySettingsTable).
		Where(goqu.Ex{"company_id": companyID}).
		ScanStruct(&settings)
	if err != nil {
		return settings, err
	}
	if !found {
		return settings, sql.ErrNoRows
	}
	return settings, nil
}

func (model *CompanySettingsModel) Create(settings CompanySettings) (CompanySettings, error) {
	settings.ID = xid.New().String()
	now := time.Now().Format("2006-01-02 15:04:05")
	settings.CreatedAt = now
	settings.UpdatedAt = now
	_, err := model.db.Insert(CompanySettingsTable).Rows(goqu.Record{
		"id":                settings.ID,
		"company_id":        settings.CompanyID,
		"industry":          settings.Industry,
		"company_size":      settings.CompanySize,
		"timezone":          settings.Timezone,
		"currency":          settings.Currency,
		"fiscal_year_start": settings.FiscalYearStart,
		"week_start_day":    settings.WeekStartDay,
		"default_language":  settings.DefaultLanguage,
		"attendance_policy": settings.AttendancePolicy,
		"payroll_config":    settings.PayrollConfig,
		"features":          settings.Features,
		"created_at":        now,
		"updated_at":        now,
	}).Executor().Exec()
	if err != nil {
		return settings, err
	}
	return model.GetByCompanyID(settings.CompanyID)
}

func (model *CompanySettingsModel) Update(companyID string, updates map[string]interface{}) error {
	updates["updated_at"] = time.Now().Format("2006-01-02 15:04:05")
	_, err := model.db.Update(CompanySettingsTable).Set(updates).
		Where(goqu.Ex{"company_id": companyID}).Executor().Exec()
	return err
}

type ShiftModel struct {
	db *goqu.Database
}

func InitShiftModel(goqu *goqu.Database) (ShiftModel, error) {
	return ShiftModel{db: goqu}, nil
}

func (model *ShiftModel) Create(shift Shift) (Shift, error) {
	shift.ID = xid.New().String()
	shift.IsActive = true
	now := time.Now().Format("2006-01-02 15:04:05")
	shift.CreatedAt = now
	shift.UpdatedAt = now
	_, err := model.db.Insert(ShiftsTable).Rows(goqu.Record{
		"id":                   shift.ID,
		"company_id":           shift.CompanyID,
		"name":                 shift.Name,
		"code":                 shift.Code,
		"start_time":           shift.StartTime,
		"end_time":             shift.EndTime,
		"grace_period_minutes": shift.GracePeriodMin,
		"is_active":            shift.IsActive,
		"color":                shift.Color,
		"description":          shift.Description,
		"created_at":           now,
		"updated_at":           now,
	}).Executor().Exec()
	if err != nil {
		return shift, err
	}
	return model.GetByID(shift.ID)
}

func (model *ShiftModel) GetByID(id string) (Shift, error) {
	shift := Shift{}
	found, err := model.db.From(ShiftsTable).Where(goqu.Ex{"id": id}).ScanStruct(&shift)
	if err != nil {
		return shift, err
	}
	if !found {
		return shift, sql.ErrNoRows
	}
	return shift, nil
}

func (model *ShiftModel) GetByCompany(companyID string) ([]Shift, error) {
	var shifts []Shift
	err := model.db.From(ShiftsTable).
		Where(goqu.Ex{"company_id": companyID, "is_active": true}).
		Order(goqu.C("start_time").Asc()).
		ScanStructs(&shifts)
	return shifts, err
}

func (model *ShiftModel) Update(id string, updates map[string]interface{}) error {
	updates["updated_at"] = time.Now().Format("2006-01-02 15:04:05")
	_, err := model.db.Update(ShiftsTable).Set(updates).
		Where(goqu.Ex{"id": id}).Executor().Exec()
	return err
}

func (model *ShiftModel) Delete(id string) error {
	_, err := model.db.Update(ShiftsTable).Set(goqu.Record{
		"is_active":  false,
		"updated_at": time.Now().Format("2006-01-02 15:04:05"),
	}).Where(goqu.Ex{"id": id}).Executor().Exec()
	return err
}

type OvertimeModel struct {
	db *goqu.Database
}

func InitOvertimeModel(goqu *goqu.Database) (OvertimeModel, error) {
	return OvertimeModel{db: goqu}, nil
}

func (model *OvertimeModel) Create(record OvertimeRecord) (OvertimeRecord, error) {
	record.ID = xid.New().String()
	record.Status = "pending"
	now := time.Now().Format("2006-01-02 15:04:05")
	record.CreatedAt = now
	record.UpdatedAt = now
	_, err := model.db.Insert(OvertimeRecordsTable).Rows(goqu.Record{
		"id":              record.ID,
		"employee_id":     record.EmployeeID,
		"company_id":      record.CompanyID,
		"date":            record.Date,
		"hours":           record.Hours,
		"type":            record.Type,
		"rate_multiplier": record.RateMultiplier,
		"status":          record.Status,
		"notes":           record.Notes,
		"created_at":      now,
		"updated_at":      now,
	}).Executor().Exec()
	if err != nil {
		return record, err
	}
	return record, nil
}

func (model *OvertimeModel) GetByEmployee(employeeID string, startDate, endDate string) ([]OvertimeRecord, error) {
	var records []OvertimeRecord
	err := model.db.From(OvertimeRecordsTable).
		Where(
			goqu.Ex{
				"employee_id": employeeID,
				"date":        goqu.Op{"gte": startDate, "lte": endDate},
			},
		).
		Order(goqu.C("date").Desc()).
		ScanStructs(&records)
	return records, err
}

func (model *OvertimeModel) GetPendingByCompany(companyID string) ([]OvertimeRecord, error) {
	var records []OvertimeRecord
	err := model.db.From(OvertimeRecordsTable).
		Where(goqu.Ex{"company_id": companyID, "status": "pending"}).
		Order(goqu.C("date").Desc()).
		ScanStructs(&records)
	return records, err
}

func (model *OvertimeModel) Approve(id, approvedBy string) error {
	_, err := model.db.Update(OvertimeRecordsTable).Set(goqu.Record{
		"status":      "approved",
		"approved_by": approvedBy,
		"updated_at":  time.Now().Format("2006-01-02 15:04:05"),
	}).Where(goqu.Ex{"id": id}).Executor().Exec()
	return err
}

func (model *OvertimeModel) Reject(id string) error {
	_, err := model.db.Update(OvertimeRecordsTable).Set(goqu.Record{
		"status":     "rejected",
		"updated_at": time.Now().Format("2006-01-02 15:04:05"),
	}).Where(goqu.Ex{"id": id}).Executor().Exec()
	return err
}

type BranchModel struct {
	db *goqu.Database
}

func InitBranchModel(goqu *goqu.Database) (BranchModel, error) {
	return BranchModel{db: goqu}, nil
}

func (model *BranchModel) Create(branch Branch) (Branch, error) {
	branch.ID = xid.New().String()
	branch.IsActive = true
	now := time.Now().Format("2006-01-02 15:04:05")
	branch.CreatedAt = now
	branch.UpdatedAt = now
	_, err := model.db.Insert(BranchesTable).Rows(goqu.Record{
		"id":              branch.ID,
		"company_id":      branch.CompanyID,
		"name":            branch.Name,
		"code":            branch.Code,
		"address":         branch.Address,
		"city":            branch.City,
		"state":           branch.State,
		"country":         branch.Country,
		"postal_code":     branch.PostalCode,
		"phone":           branch.Phone,
		"email":           branch.Email,
		"manager_id":      branch.ManagerID,
		"latitude":        branch.Latitude,
		"longitude":       branch.Longitude,
		"radius_meters":   branch.RadiusMeters,
		"is_headquarters": branch.IsHeadquarters,
		"is_active":       branch.IsActive,
		"created_at":      now,
		"updated_at":      now,
	}).Executor().Exec()
	if err != nil {
		return branch, err
	}
	return model.GetByID(branch.ID)
}

func (model *BranchModel) GetByID(id string) (Branch, error) {
	branch := Branch{}
	found, err := model.db.From(BranchesTable).Where(goqu.Ex{"id": id}).ScanStruct(&branch)
	if err != nil {
		return branch, err
	}
	if !found {
		return branch, sql.ErrNoRows
	}
	return branch, nil
}

func (model *BranchModel) GetByCompany(companyID string) ([]Branch, error) {
	var branches []Branch
	err := model.db.From(BranchesTable).
		Where(goqu.Ex{"company_id": companyID, "is_active": true}).
		Order(goqu.C("is_headquarters").Desc(), goqu.C("name").Asc()).
		ScanStructs(&branches)
	return branches, err
}

func (model *BranchModel) Update(id string, updates map[string]interface{}) error {
	updates["updated_at"] = time.Now().Format("2006-01-02 15:04:05")
	_, err := model.db.Update(BranchesTable).Set(updates).
		Where(goqu.Ex{"id": id}).Executor().Exec()
	return err
}

func (model *BranchModel) Delete(id string) error {
	_, err := model.db.Update(BranchesTable).Set(goqu.Record{
		"is_active":  false,
		"updated_at": time.Now().Format("2006-01-02 15:04:05"),
	}).Where(goqu.Ex{"id": id}).Executor().Exec()
	return err
}

type OrgUnitModel struct {
	db *goqu.Database
}

func InitOrgUnitModel(goqu *goqu.Database) (OrgUnitModel, error) {
	return OrgUnitModel{db: goqu}, nil
}

func (model *OrgUnitModel) Create(unit OrgUnit) (OrgUnit, error) {
	unit.ID = xid.New().String()
	unit.CreatedAt = time.Now().Format("2006-01-02 15:04:05")
	_, err := model.db.Insert(OrgUnitsTable).Rows(goqu.Record{
		"id":          unit.ID,
		"company_id":  unit.CompanyID,
		"name":        unit.Name,
		"parent_id":   unit.ParentID,
		"unit_type":   unit.UnitType,
		"manager_id":  unit.ManagerID,
		"description": unit.Description,
		"created_at":  unit.CreatedAt,
	}).Executor().Exec()
	if err != nil {
		return unit, err
	}
	return model.GetByID(unit.ID)
}

func (model *OrgUnitModel) GetByID(id string) (OrgUnit, error) {
	unit := OrgUnit{}
	found, err := model.db.From(OrgUnitsTable).Where(goqu.Ex{"id": id}).ScanStruct(&unit)
	if err != nil {
		return unit, err
	}
	if !found {
		return unit, sql.ErrNoRows
	}
	return unit, nil
}

func (model *OrgUnitModel) GetTreeByCompany(companyID string) ([]OrgUnit, error) {
	var units []OrgUnit
	err := model.db.From(OrgUnitsTable).
		Where(goqu.Ex{"company_id": companyID}).
		Order(goqu.C("parent_id").Asc(), goqu.C("name").Asc()).
		ScanStructs(&units)
	return units, err
}

func (model *OrgUnitModel) Update(id string, updates map[string]interface{}) error {
	_, err := model.db.Update(OrgUnitsTable).Set(updates).
		Where(goqu.Ex{"id": id}).Executor().Exec()
	return err
}

func (model *OrgUnitModel) Delete(id string) error {
	_, err := model.db.Delete(OrgUnitsTable).Where(goqu.Ex{"id": id}).Executor().Exec()
	return err
}
