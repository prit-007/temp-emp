package models

import (
	"context"
	"database/sql"
	"time"

	"github.com/doug-martin/goqu/v9"
	"github.com/rs/xid"
)

const LeaveRequestsTable = "leave_requests"
const LeaveBalancesTable = "leave_balances"
const LeaveTypesTable = "leave_types"

type LeaveType struct {
	ID          string  `json:"id"`
	Name        string  `json:"name" db:"name"`
	AnnualLimit float64 `json:"annual_limit" db:"annual_limit"`
	Description string  `json:"description,omitempty" db:"description"`
	CreatedAt   string  `json:"created_at,omitempty" db:"created_at"`
}

type LeaveRequest struct {
	ID            string  `json:"id"`
	EmployeeID    string  `json:"employee_id" db:"employee_id"`
	LeaveTypeID   string  `json:"leave_type_id" db:"leave_type_id"`
	StartDate     string  `json:"start_date" db:"start_date"`
	EndDate       string  `json:"end_date" db:"end_date"`
	DaysRequested float64 `json:"days_requested" db:"days_requested"`
	Reason        string  `json:"reason,omitempty" db:"reason"`
	AttachmentURL string  `json:"attachment_url,omitempty" db:"attachment_url"`
	Status        string  `json:"status" db:"status"`
	ApprovedBy    *string `json:"approved_by,omitempty" db:"approved_by"`
	ApprovedAt    *string `json:"approved_at,omitempty" db:"approved_at"`
	CreatedAt     string  `json:"created_at,omitempty" db:"created_at"`
	DeletedAt     *string `json:"deleted_at,omitempty" db:"deleted_at"`
}

type LeaveBalance struct {
	ID             string  `json:"id"`
	EmployeeID     string  `json:"employee_id" db:"employee_id"`
	LeaveTypeID    string  `json:"leave_type_id" db:"leave_type_id"`
	Year           int     `json:"year" db:"year"`
	TotalAvailable float64 `json:"total_available" db:"total_available"`
	Used           float64 `json:"used" db:"used"`
	Pending        float64 `json:"pending" db:"pending"`
	Available      float64 `json:"available" db:"available"`
	AsOfDate       string  `json:"as_of_date" db:"as_of_date"`
	UpdatedAt      string  `json:"updated_at,omitempty" db:"updated_at"`
}

type LeaveModel struct {
	db *goqu.Database
}

func InitLeaveModel(goqu *goqu.Database) (LeaveModel, error) {
	return LeaveModel{db: goqu}, nil
}

func (model *LeaveModel) GetAllLeaveTypes(companyID string) ([]LeaveType, error) {
	var leaveTypes []LeaveType
	err := model.db.From(LeaveTypesTable).Where(goqu.Ex{"company_id": companyID}).ScanStructs(&leaveTypes)
	return leaveTypes, err
}

func (model *LeaveModel) GetLeaveTypeByID(id string, companyID string) (LeaveType, error) {
	leaveType := LeaveType{}
	found, err := model.db.From(LeaveTypesTable).Where(goqu.Ex{"id": id, "company_id": companyID}).ScanStruct(&leaveType)
	if err != nil {
		return leaveType, err
	}
	if !found {
		return leaveType, sql.ErrNoRows
	}
	return leaveType, nil
}

func (model *LeaveModel) CreateLeaveRequest(request LeaveRequest, companyID string) (LeaveRequest, error) {
	request.ID = xid.New().String()
	request.Status = "pending"
	request.CreatedAt = time.Now().Format(time.RFC3339)

	_, err := model.db.Insert(LeaveRequestsTable).Rows(goqu.Record{
		"id":             request.ID,
		"employee_id":    request.EmployeeID,
		"leave_type_id":  request.LeaveTypeID,
		"start_date":     request.StartDate,
		"end_date":       request.EndDate,
		"days_requested": request.DaysRequested,
		"reason":         request.Reason,
		"attachment_url": request.AttachmentURL,
		"status":         request.Status,
		"created_at":     request.CreatedAt,
		"company_id":     companyID,
	}).Executor().Exec()
	if err != nil {
		return request, err
	}
	return model.GetLeaveRequestByID(request.ID)
}

func (model *LeaveModel) GetLeaveRequestByID(id string) (LeaveRequest, error) {
	request := LeaveRequest{}
	found, err := model.db.From(LeaveRequestsTable).Where(goqu.Ex{"id": id}).ScanStruct(&request)
	if err != nil {
		return request, err
	}
	if !found {
		return request, sql.ErrNoRows
	}
	return request, nil
}

func (model *LeaveModel) GetActiveLeaveRequestsForEmployee(ctx context.Context, employeeID, companyID, asOfDate string) ([]LeaveRequest, error) {
	var requests []LeaveRequest
	err := model.db.From(LeaveRequestsTable).
		Where(goqu.Ex{
			"employee_id": employeeID,
			"company_id":  companyID,
			"status":      "approved",
		}).
		Where(goqu.C("start_date").Lte(asOfDate)).
		Where(goqu.C("end_date").Gte(asOfDate)).
		ScanStructs(&requests)
	return requests, err
}

func (model *LeaveModel) GetLeaveRequestsByEmployee(employeeID string, companyID string) ([]LeaveRequest, error) {
	var requests []LeaveRequest
	err := model.db.From(LeaveRequestsTable).
		Where(goqu.Ex{"employee_id": employeeID, "company_id": companyID}).
		Order(goqu.C("created_at").Desc()).
		ScanStructs(&requests)
	return requests, err
}

func (model *LeaveModel) GetPendingLeaveRequestsForManager(managerID string, companyID string) ([]LeaveRequest, error) {
	var requests []LeaveRequest
	err := model.db.From(LeaveRequestsTable).
		Where(goqu.Ex{
			"status":     "pending",
			"company_id": companyID,
			"employee_id": goqu.Dialect("postgres").From("employees").
				Select("id").
				Where(goqu.Ex{"manager_id": managerID}),
		}).
		Order(goqu.C("created_at").Desc()).
		ScanStructs(&requests)
	return requests, err
}

func (model *LeaveModel) ApproveLeaveRequest(requestID, approverID string) error {
	now := time.Now().Format(time.RFC3339)
	_, err := model.db.Update(LeaveRequestsTable).Set(goqu.Record{
		"status":      "approved",
		"approved_by": approverID,
		"approved_at": now,
	}).Where(goqu.Ex{
		"id":     requestID,
		"status": "pending",
	}).Executor().Exec()
	return err
}

func (model *LeaveModel) RejectLeaveRequest(requestID, approverID string) error {
	now := time.Now().Format(time.RFC3339)
	_, err := model.db.Update(LeaveRequestsTable).Set(goqu.Record{
		"status":      "rejected",
		"approved_by": approverID,
		"approved_at": now,
	}).Where(goqu.Ex{
		"id":     requestID,
		"status": "pending",
	}).Executor().Exec()
	return err
}

func (model *LeaveModel) CancelLeaveRequest(requestID, employeeID string) error {
	now := time.Now().Format(time.RFC3339)
	_, err := model.db.Update(LeaveRequestsTable).Set(goqu.Record{
		"status":     "canceled",
		"deleted_at": now,
	}).Where(goqu.Ex{
		"id":          requestID,
		"employee_id": employeeID,
		"status":      "pending",
	}).Executor().Exec()
	return err
}

func (model *LeaveModel) GetLeaveBalance(employeeID string, leaveTypeID string, year int, companyID string) (LeaveBalance, error) {
	balance := LeaveBalance{}
	found, err := model.db.From(LeaveBalancesTable).
		Where(goqu.Ex{
			"employee_id":   employeeID,
			"leave_type_id": leaveTypeID,
			"year":          year,
			"company_id":    companyID,
		}).
		ScanStruct(&balance)
	if err != nil {
		return balance, err
	}
	if !found {
		return balance, sql.ErrNoRows
	}
	return balance, nil
}

func (model *LeaveModel) GetAllLeaveBalances(employeeID string, year int, companyID string) ([]LeaveBalance, error) {
	var balances []LeaveBalance
	err := model.db.From(LeaveBalancesTable).
		Where(goqu.Ex{
			"employee_id": employeeID,
			"year":        year,
			"company_id":  companyID,
		}).
		ScanStructs(&balances)
	return balances, err
}

func (model *LeaveModel) UpdateLeaveBalanceAfterApproval(employeeID, leaveTypeID string, daysUsed float64, year int, companyID string) error {
	_, err := model.db.Update(LeaveBalancesTable).Set(goqu.Record{
		"used":       goqu.L("used + ?", daysUsed),
		"pending":    goqu.L("pending - ?", daysUsed),
		"updated_at": time.Now().Format(time.RFC3339),
	}).Where(goqu.Ex{
		"employee_id":   employeeID,
		"leave_type_id": leaveTypeID,
		"year":          year,
		"company_id":    companyID,
	}).Executor().Exec()
	return err
}

func (model *LeaveModel) UpdateLeaveBalanceAfterRejection(employeeID, leaveTypeID string, daysPending float64, year int, companyID string) error {
	_, err := model.db.Update(LeaveBalancesTable).Set(goqu.Record{
		"pending":    goqu.L("pending - ?", daysPending),
		"updated_at": time.Now().Format(time.RFC3339),
	}).Where(goqu.Ex{
		"employee_id":   employeeID,
		"leave_type_id": leaveTypeID,
		"year":          year,
		"company_id":    companyID,
	}).Executor().Exec()
	return err
}

func (model *LeaveModel) UpdateLeaveBalanceAfterRequest(employeeID, leaveTypeID string, daysPending float64, year int, companyID string) error {
	_, err := model.db.Update(LeaveBalancesTable).Set(goqu.Record{
		"pending":    goqu.L("pending + ?", daysPending),
		"updated_at": time.Now().Format(time.RFC3339),
	}).Where(goqu.Ex{
		"employee_id":   employeeID,
		"leave_type_id": leaveTypeID,
		"year":          year,
		"company_id":    companyID,
	}).Executor().Exec()
	return err
}
