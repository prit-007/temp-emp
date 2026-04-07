package services

import (
	"context"

	"github.com/doug-martin/goqu/v9"

	"github.com/employeepro/backend/models"
)

type ReportService struct {
	reportModel *models.ReportModel
	db          *goqu.Database
}

func NewReportService(reportModel *models.ReportModel, db *goqu.Database) *ReportService {
	return &ReportService{
		reportModel: reportModel,
		db:          db,
	}
}

func (svc *ReportService) GetCompanySummary(ctx context.Context, companyID string) (models.CompanySummary, error) {
	return svc.reportModel.GetCompanySummary(companyID)
}

func (svc *ReportService) GetAttendanceReport(ctx context.Context, companyID string, startDate, endDate string) ([]models.AttendanceReport, error) {
	var reports []models.AttendanceReport
	err := svc.db.From(models.AttendanceSummariesTable).
		Select(
			goqu.C("employee_id"),
			goqu.COUNT(goqu.C("id")).As("total_days"),
			goqu.COUNT(goqu.I("status").Eq("present")).As("present_days"),
			goqu.COUNT(goqu.I("status").Eq("absent")).As("absent_days"),
			goqu.SUM(goqu.C("total_hours")).As("total_hours"),
		).
		Where(
			goqu.C("company_id").Eq(companyID),
			goqu.C("date").Gte(startDate),
			goqu.C("date").Lte(endDate),
		).
		GroupBy(goqu.C("employee_id")).
		ScanStructs(&reports)
	return reports, err
}

func (svc *ReportService) GetLeaveReport(ctx context.Context, companyID string, year int) ([]models.LeaveReport, error) {
	var reports []models.LeaveReport
	err := svc.db.From(models.LeaveBalancesTable).
		Where(
			goqu.C("company_id").Eq(companyID),
			goqu.C("year").Eq(year),
		).
		ScanStructs(&reports)
	return reports, err
}

func (svc *ReportService) GetPayrollReport(ctx context.Context, companyID string, month string) ([]models.PayrollReport, error) {
	var reports []models.PayrollReport
	err := svc.db.From(models.PayrollLedgerTable).
		Select(
			goqu.C("employee_id"),
			goqu.C("payroll_month"),
			goqu.C("status"),
			goqu.SUM(goqu.I("amount")).As("net_pay"),
		).
		Where(
			goqu.C("company_id").Eq(companyID),
			goqu.C("payroll_month").Eq(month),
		).
		GroupBy(goqu.C("employee_id"), goqu.C("payroll_month"), goqu.C("status")).
		ScanStructs(&reports)
	return reports, err
}
