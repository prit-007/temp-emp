package services

import (
	"context"
	"database/sql"
	"fmt"
	"time"

	"github.com/doug-martin/goqu/v9"

	"github.com/employeepro/backend/models"
)

type PayrollService struct {
	payrollModel *models.PayrollModel
	db           *goqu.Database
}

func NewPayrollService(payrollModel *models.PayrollModel, db *goqu.Database) *PayrollService {
	return &PayrollService{
		payrollModel: payrollModel,
		db:           db,
	}
}

func (svc *PayrollService) CreateLedgerEntry(ctx context.Context, entry models.PayrollLedgerEntry, companyID string) (models.PayrollLedgerEntry, error) {
	if entry.Status == "" {
		entry.Status = "draft"
	}
	return svc.payrollModel.InsertLedgerEntry(entry, companyID)
}

func (svc *PayrollService) ApproveLedgerEntry(ctx context.Context, entryID, approverID string, companyID string) error {
	return svc.payrollModel.ApproveEntry(entryID, approverID, companyID)
}

func (svc *PayrollService) ReverseLedgerEntry(ctx context.Context, originalEntryID, reason, approverID string, companyID string) error {
	var original models.PayrollLedgerEntry
	found, err := svc.db.From(models.PayrollLedgerTable).Where(
		goqu.C("id").Eq(originalEntryID),
		goqu.C("company_id").Eq(companyID),
	).ScanStruct(&original)
	if err != nil {
		return err
	}
	if !found {
		return sql.ErrNoRows
	}

	reversal := models.PayrollLedgerEntry{
		EmployeeID:   original.EmployeeID,
		PayrollMonth: original.PayrollMonth,
		EntryType:    "reversal",
		Description:  reason,
		Amount:       -original.Amount,
		ReversalOfID: originalEntryID,
		Status:       "approved",
		CreatedBy:    approverID,
	}

	_, err = svc.payrollModel.InsertLedgerEntry(reversal, companyID)
	return err
}

func (svc *PayrollService) GetEmployeeLedger(ctx context.Context, employeeID string, month string, companyID string) ([]models.PayrollLedgerEntry, error) {
	return svc.payrollModel.GetEntriesByEmployeeMonth(employeeID, month, companyID)
}

func (svc *PayrollService) CalculatePayroll(ctx context.Context, month string, companyID string) error {
	rules, err := svc.payrollModel.GetRulesByType("base_salary", companyID)
	if err != nil {
		return fmt.Errorf("failed to fetch payroll rules: %w", err)
	}
	_ = rules
	_ = time.Now()
	return nil
}
