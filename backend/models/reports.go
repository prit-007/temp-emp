package models

import (
	"time"

	"github.com/doug-martin/goqu/v9"
	"github.com/rs/xid"
)

const ReportsTable = "reports"

type Report struct {
	ID          string                 `json:"id"`
	CompanyID   string                 `json:"company_id" db:"company_id"`
	ReportType  string                 `json:"report_type" db:"report_type"`
	Title       string                 `json:"title" db:"title"`
	Parameters  map[string]interface{} `json:"parameters,omitempty" db:"parameters"`
	GeneratedBy string                 `json:"generated_by" db:"generated_by"`
	GeneratedAt time.Time              `json:"generated_at,omitempty" db:"generated_at"`
	FileURL     string                 `json:"file_url,omitempty" db:"file_url"`
}

type AttendanceReport struct {
	EmployeeID   string  `json:"employee_id"`
	EmployeeName string  `json:"employee_name"`
	TotalDays    int     `json:"total_days"`
	PresentDays  int     `json:"present_days"`
	AbsentDays   int     `json:"absent_days"`
	LeaveDays    int     `json:"leave_days"`
	LateDays     int     `json:"late_days"`
	TotalHours   float64 `json:"total_hours"`
	AverageHours float64 `json:"average_hours"`
}

type PayrollReport struct {
	EmployeeID   string  `json:"employee_id"`
	EmployeeName string  `json:"employee_name"`
	BaseSalary   float64 `json:"base_salary"`
	Deductions   float64 `json:"deductions"`
	Bonuses      float64 `json:"bonuses"`
	NetPay       float64 `json:"net_pay"`
	Month        string  `json:"month"`
	Status       string  `json:"status"`
}

type LeaveReport struct {
	EmployeeID   string  `json:"employee_id"`
	EmployeeName string  `json:"employee_name"`
	LeaveType    string  `json:"leave_type"`
	TotalAllowed float64 `json:"total_allowed"`
	Used         float64 `json:"used"`
	Pending      float64 `json:"pending"`
	Available    float64 `json:"available"`
}

type CompanySummary struct {
	TotalEmployees int     `json:"total_employees"`
	ActiveToday    int     `json:"active_today"`
	OnLeave        int     `json:"on_leave"`
	TotalProjects  int     `json:"total_projects"`
	ActiveTasks    int     `json:"active_tasks"`
	PendingLeaves  int     `json:"pending_leaves"`
	TotalPayroll   float64 `json:"total_payroll"`
	PendingPayroll float64 `json:"pending_payroll"`
}

type ReportModel struct {
	db *goqu.Database
}

func InitReportModel(goqu *goqu.Database) (ReportModel, error) {
	return ReportModel{db: goqu}, nil
}

func (model *ReportModel) SaveReport(report Report) (Report, error) {
	report.ID = xid.New().String()
	report.GeneratedAt = time.Now()
	_, err := model.db.Insert(ReportsTable).Rows(goqu.Record{
		"id":           report.ID,
		"company_id":   report.CompanyID,
		"report_type":  report.ReportType,
		"title":        report.Title,
		"parameters":   report.Parameters,
		"generated_by": report.GeneratedBy,
		"generated_at": report.GeneratedAt,
		"file_url":     report.FileURL,
	}).Executor().Exec()
	if err != nil {
		return report, err
	}
	return report, nil
}

func (model *ReportModel) GetCompanySummary(companyID string) (CompanySummary, error) {
	summary := CompanySummary{}

	totalEmp, _ := model.db.From(UserTable).
		Where(goqu.Ex{"company_id": companyID, "status": "active"}).Count()
	summary.TotalEmployees = int(totalEmp)

	presentToday, _ := model.db.From(AttendanceSummariesTable).
		Where(goqu.Ex{
			"company_id": companyID,
			"date":       time.Now().Format("2006-01-02"),
			"status":     "present",
		}).Count()
	summary.ActiveToday = int(presentToday)

	onLeave, _ := model.db.From(LeaveRequestsTable).
		Where(goqu.Ex{
			"company_id": companyID,
			"status":     "approved",
			"start_date": goqu.Op{"lte": time.Now().Format("2006-01-02")},
			"end_date":   goqu.Op{"gte": time.Now().Format("2006-01-02")},
		}).Count()
	summary.OnLeave = int(onLeave)

	pendingLeaves, _ := model.db.From(LeaveRequestsTable).
		Where(goqu.Ex{"company_id": companyID, "status": "pending"}).Count()
	summary.PendingLeaves = int(pendingLeaves)

	activeTasks, _ := model.db.From(TasksTable).
		Where(goqu.Ex{"company_id": companyID, "status": goqu.Op{"in": []string{"todo", "in_progress", "review"}}}).Count()
	summary.ActiveTasks = int(activeTasks)

	return summary, nil
}
