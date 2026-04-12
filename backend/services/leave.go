package services

import (
	"context"
	"errors"
	"fmt"
	"time"

	"github.com/doug-martin/goqu/v9"
	"github.com/rs/xid"

	"github.com/employeepro/backend/constants"
	"github.com/employeepro/backend/models"
	"github.com/employeepro/backend/pkg/events"
)

type LeaveService struct {
	leaveModel *models.LeaveModel
	db         *goqu.Database
	events     *events.Events
}

func NewLeaveService(leaveModel *models.LeaveModel, db *goqu.Database, events *events.Events) *LeaveService {
	return &LeaveService{
		leaveModel: leaveModel,
		db:         db,
		events:     events,
	}
}

func (svc *LeaveService) GetAllLeaveTypes(ctx context.Context, companyID string) ([]models.LeaveType, error) {
	return svc.leaveModel.GetAllLeaveTypes(companyID)
}

func (svc *LeaveService) CreateLeaveRequest(ctx context.Context, employeeID, leaveTypeID string, startDate, endDate time.Time, reason string, attachmentURL string, companyID string) (models.LeaveRequest, error) {
	leaveType, err := svc.leaveModel.GetLeaveTypeByID(leaveTypeID, companyID)
	if err != nil {
		return models.LeaveRequest{}, fmt.Errorf("invalid leave type: %w", err)
	}

	if endDate.Before(startDate) {
		return models.LeaveRequest{}, errors.New("end date must be after start date")
	}

	daysRequested := endDate.Sub(startDate).Hours()/24 + 1

	year := startDate.Year()
	balance, err := svc.leaveModel.GetLeaveBalance(employeeID, leaveTypeID, year, companyID)
	if err != nil {
		return models.LeaveRequest{}, fmt.Errorf("could not fetch leave balance: %w", err)
	}

	available := balance.TotalAvailable - balance.Used - balance.Pending
	if available < daysRequested {
		return models.LeaveRequest{}, fmt.Errorf("insufficient leave balance: requested %.2f, available %.2f", daysRequested, available)
	}

	request := models.LeaveRequest{
		EmployeeID:    employeeID,
		LeaveTypeID:   leaveTypeID,
		StartDate:     startDate.Format("2006-01-02"),
		EndDate:       endDate.Format("2006-01-02"),
		DaysRequested: daysRequested,
		Reason:        reason,
		AttachmentURL: attachmentURL,
	}

	result, err := svc.leaveModel.CreateLeaveRequest(request, companyID)
	if err != nil {
		return models.LeaveRequest{}, fmt.Errorf("failed to create leave request: %w", err)
	}

	err = svc.leaveModel.UpdateLeaveBalanceAfterRequest(employeeID, leaveTypeID, daysRequested, year, companyID)
	if err != nil {
		return models.LeaveRequest{}, fmt.Errorf("failed to update leave balance: %w", err)
	}

	svc.events.Publish(constants.EventLeaveCreated, map[string]interface{}{
		"leave_id":    result.ID,
		"employee_id": employeeID,
		"leave_type":  leaveType.Name,
		"days":        daysRequested,
	})

	return result, nil
}

func (svc *LeaveService) GetLeaveRequestsByEmployee(ctx context.Context, employeeID string, companyID string) ([]models.LeaveRequest, error) {
	return svc.leaveModel.GetLeaveRequestsByEmployee(employeeID, companyID)
}

func (svc *LeaveService) GetLeaveRequestByID(ctx context.Context, requestID string) (models.LeaveRequest, error) {
	return svc.leaveModel.GetLeaveRequestByID(requestID)
}

func (svc *LeaveService) GetPendingLeaveRequestsForManager(ctx context.Context, managerID string, companyID string) ([]models.LeaveRequest, error) {
	return svc.leaveModel.GetPendingLeaveRequestsForManager(managerID, companyID)
}

func (svc *LeaveService) ApproveLeaveRequest(ctx context.Context, requestID, approverID string, companyID string) error {
	request, err := svc.leaveModel.GetLeaveRequestByID(requestID)
	if err != nil {
		return fmt.Errorf("leave request not found: %w", err)
	}

	if request.Status != "pending" {
		return fmt.Errorf("leave request is not in pending state, current status: %s", request.Status)
	}

	err = svc.leaveModel.ApproveLeaveRequest(requestID, approverID)
	if err != nil {
		return fmt.Errorf("failed to approve leave request: %w", err)
	}

	startDate, _ := time.Parse("2006-01-02", request.StartDate)
	year := startDate.Year()
	err = svc.leaveModel.UpdateLeaveBalanceAfterApproval(request.EmployeeID, request.LeaveTypeID, request.DaysRequested, year, companyID)
	if err != nil {
		return fmt.Errorf("failed to update leave balance after approval: %w", err)
	}

	svc.events.Publish(constants.EventLeaveApproved, map[string]interface{}{
		"leave_id":    requestID,
		"employee_id": request.EmployeeID,
		"approved_by": approverID,
	})

	return nil
}

func (svc *LeaveService) RejectLeaveRequest(ctx context.Context, requestID, approverID string, companyID string) error {
	request, err := svc.leaveModel.GetLeaveRequestByID(requestID)
	if err != nil {
		return fmt.Errorf("leave request not found: %w", err)
	}

	if request.Status != "pending" {
		return fmt.Errorf("leave request is not in pending state, current status: %s", request.Status)
	}

	err = svc.leaveModel.RejectLeaveRequest(requestID, approverID)
	if err != nil {
		return fmt.Errorf("failed to reject leave request: %w", err)
	}

	startDate, _ := time.Parse("2006-01-02", request.StartDate)
	year := startDate.Year()
	err = svc.leaveModel.UpdateLeaveBalanceAfterRejection(request.EmployeeID, request.LeaveTypeID, request.DaysRequested, year, companyID)
	if err != nil {
		return fmt.Errorf("failed to update leave balance after rejection: %w", err)
	}

	svc.events.Publish(constants.EventLeaveRejected, map[string]interface{}{
		"leave_id":    requestID,
		"employee_id": request.EmployeeID,
		"rejected_by": approverID,
	})

	return nil
}

func (svc *LeaveService) CancelLeaveRequest(ctx context.Context, requestID, employeeID string, companyID string) error {
	request, err := svc.leaveModel.GetLeaveRequestByID(requestID)
	if err != nil {
		return fmt.Errorf("leave request not found: %w", err)
	}

	if request.EmployeeID != employeeID {
		return errors.New("cannot cancel another employee's leave request")
	}

	if request.Status != "pending" {
		return fmt.Errorf("only pending leave requests can be canceled, current status: %s", request.Status)
	}

	err = svc.leaveModel.CancelLeaveRequest(requestID, employeeID)
	if err != nil {
		return fmt.Errorf("failed to cancel leave request: %w", err)
	}

	startDate, _ := time.Parse("2006-01-02", request.StartDate)
	year := startDate.Year()
	err = svc.leaveModel.UpdateLeaveBalanceAfterRejection(request.EmployeeID, request.LeaveTypeID, request.DaysRequested, year, companyID)
	if err != nil {
		return fmt.Errorf("failed to update leave balance after cancellation: %w", err)
	}

	return nil
}

func (svc *LeaveService) GetLeaveBalances(ctx context.Context, employeeID string, year int, companyID string) ([]models.LeaveBalance, error) {
	return svc.leaveModel.GetAllLeaveBalances(employeeID, year, companyID)
}

func (svc *LeaveService) CreateLeaveType(ctx context.Context, leaveType models.LeaveType, companyID string) (models.LeaveType, error) {
	leaveType.ID = xid.New().String()
	leaveType.CreatedAt = time.Now().Format(time.RFC3339)

	_, err := svc.db.Insert(models.LeaveTypesTable).Rows(goqu.Record{
		"id":           leaveType.ID,
		"name":         leaveType.Name,
		"annual_limit": leaveType.AnnualLimit,
		"description":  leaveType.Description,
		"created_at":   leaveType.CreatedAt,
		"company_id":   companyID,
	}).Executor().Exec()
	if err != nil {
		return leaveType, fmt.Errorf("failed to create leave type: %w", err)
	}
	return svc.leaveModel.GetLeaveTypeByID(leaveType.ID, companyID)
}

func (svc *LeaveService) UpdateLeaveType(ctx context.Context, id string, updates map[string]interface{}, companyID string) error {
	_, err := svc.db.Update(models.LeaveTypesTable).Set(updates).
		Where(goqu.Ex{"id": id, "company_id": companyID}).Executor().Exec()
	return err
}

func (svc *LeaveService) DeleteLeaveType(ctx context.Context, id string, companyID string) error {
	_, err := svc.db.Delete(models.LeaveTypesTable).
		Where(goqu.Ex{"id": id, "company_id": companyID}).Executor().Exec()
	return err
}
