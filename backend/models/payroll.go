package models

import (
	"time"

	"github.com/doug-martin/goqu/v9"
	"github.com/rs/xid"
)

const PayrollLedgerTable = "payroll_ledger"
const PayrollRulesTable = "payroll_rules"
const PayrollSummariesTable = "payroll_summaries"

type PayrollLedgerEntry struct {
	ID              string    `json:"id"`
	EmployeeID      string    `json:"employee_id" db:"employee_id"`
	PayrollMonth    time.Time `json:"payroll_month" db:"payroll_month"`
	EntryType       string    `json:"entry_type" db:"entry_type"`
	Description     string    `json:"description" db:"description"`
	Amount          float64   `json:"amount" db:"amount"`
	ReferenceRuleID string    `json:"reference_rule_id,omitempty" db:"reference_rule_id"`
	ReversalOfID    string    `json:"reversal_of_id,omitempty" db:"reversal_of_id"`
	Status          string    `json:"status" db:"status"`
	CreatedAt       time.Time `json:"created_at,omitempty" db:"created_at"`
	CreatedBy       string    `json:"created_by" db:"created_by"`
	ApprovedAt      time.Time `json:"approved_at,omitempty" db:"approved_at"`
	ApprovedBy      string    `json:"approved_by,omitempty" db:"approved_by"`
}

type PayrollRule struct {
	ID             string    `json:"id"`
	RuleType       string    `json:"rule_type" db:"rule_type"`
	EffectiveFrom  time.Time `json:"effective_from" db:"effective_from"`
	EffectiveTo    time.Time `json:"effective_to,omitempty" db:"effective_to"`
	RuleDefinition string    `json:"rule_definition" db:"rule_definition"`
	Description    string    `json:"description,omitempty" db:"description"`
	CreatedAt      time.Time `json:"created_at,omitempty" db:"created_at"`
}

type PayrollModel struct {
	db *goqu.Database
}

func InitPayrollModel(goqu *goqu.Database) (PayrollModel, error) {
	return PayrollModel{db: goqu}, nil
}

func (model *PayrollModel) InsertLedgerEntry(entry PayrollLedgerEntry, companyID string) (PayrollLedgerEntry, error) {
	entry.ID = xid.New().String()
	entry.Status = "draft"
	entry.CreatedAt = time.Now()
	_, err := model.db.Insert(PayrollLedgerTable).Rows(goqu.Record{
		"id":                entry.ID,
		"employee_id":       entry.EmployeeID,
		"payroll_month":     entry.PayrollMonth,
		"entry_type":        entry.EntryType,
		"description":       entry.Description,
		"amount":            entry.Amount,
		"reference_rule_id": entry.ReferenceRuleID,
		"reversal_of_id":    entry.ReversalOfID,
		"status":            entry.Status,
		"created_by":        entry.CreatedBy,
		"created_at":        entry.CreatedAt,
		"company_id":        companyID,
	}).Executor().Exec()
	if err != nil {
		return entry, err
	}
	return entry, nil
}

func (model *PayrollModel) ApproveEntry(entryID, approverID string, companyID string) error {
	_, err := model.db.Update(PayrollLedgerTable).Set(goqu.Record{
		"status":      "approved",
		"approved_by": approverID,
		"approved_at": time.Now(),
	}).Where(goqu.C("id").Eq(entryID), goqu.C("status").Eq("draft"), goqu.C("company_id").Eq(companyID)).Executor().Exec()
	return err
}

func (model *PayrollModel) GetEntriesByEmployeeMonth(employeeID string, month string, companyID string) ([]PayrollLedgerEntry, error) {
	var entries []PayrollLedgerEntry
	err := model.db.From(PayrollLedgerTable).Where(
		goqu.C("employee_id").Eq(employeeID),
		goqu.C("payroll_month").Eq(month),
		goqu.C("company_id").Eq(companyID),
	).ScanStructs(&entries)
	return entries, err
}

func (model *PayrollModel) GetRulesByType(ruleType string, companyID string) ([]PayrollRule, error) {
	var rules []PayrollRule
	err := model.db.From(PayrollRulesTable).Where(
		goqu.C("rule_type").Eq(ruleType),
		goqu.C("company_id").Eq(companyID),
	).ScanStructs(&rules)
	return rules, err
}
