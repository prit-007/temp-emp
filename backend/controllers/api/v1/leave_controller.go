package v1

import (
	"net/http"
	"time"

	"github.com/doug-martin/goqu/v9"
	"github.com/employeepro/backend/constants"
	"github.com/employeepro/backend/models"
	"github.com/employeepro/backend/pkg/events"
	"github.com/employeepro/backend/services"
	"github.com/employeepro/backend/utils"
	"github.com/gofiber/fiber/v2"
	"go.uber.org/zap"
)

type LeaveController struct {
	leaveService *services.LeaveService
	logger       *zap.Logger
}

func NewLeaveController(goqu *goqu.Database, logger *zap.Logger, events *events.Events) (*LeaveController, error) {
	leaveModel, err := models.InitLeaveModel(goqu)
	if err != nil {
		return nil, err
	}

	leaveSvc := services.NewLeaveService(&leaveModel, goqu, events)

	return &LeaveController{
		leaveService: leaveSvc,
		logger:       logger,
	}, nil
}

func (ctrl *LeaveController) GetLeaveTypes(c *fiber.Ctx) error {
	companyID := c.Locals(constants.ContextCompanyId).(string)
	types, err := ctrl.leaveService.GetAllLeaveTypes(c.Context(), companyID)
	if err != nil {
		ctrl.logger.Error("get leave types failed", zap.Error(err))
		return utils.JSONError(c, http.StatusInternalServerError, err.Error())
	}

	return utils.JSONSuccess(c, http.StatusOK, types)
}

func (ctrl *LeaveController) CreateLeaveRequest(c *fiber.Ctx) error {
	var req struct {
		LeaveTypeID   string `json:"leave_type_id" validate:"required"`
		StartDate     string `json:"start_date" validate:"required"`
		EndDate       string `json:"end_date" validate:"required"`
		Reason        string `json:"reason"`
		AttachmentURL string `json:"attachment_url"`
	}

	if err := c.BodyParser(&req); err != nil {
		return utils.JSONFail(c, http.StatusBadRequest, "invalid request")
	}

	startDate, err := time.Parse("2006-01-02", req.StartDate)
	if err != nil {
		return utils.JSONFail(c, http.StatusBadRequest, "invalid start_date format, use YYYY-MM-DD")
	}

	endDate, err := time.Parse("2006-01-02", req.EndDate)
	if err != nil {
		return utils.JSONFail(c, http.StatusBadRequest, "invalid end_date format, use YYYY-MM-DD")
	}

	employeeID := c.Locals(constants.ContextUid).(string)
	companyID := c.Locals(constants.ContextCompanyId).(string)

	result, err := ctrl.leaveService.CreateLeaveRequest(c.Context(), employeeID, req.LeaveTypeID, startDate, endDate, req.Reason, req.AttachmentURL, companyID)
	if err != nil {
		ctrl.logger.Error("create leave request failed", zap.Error(err))
		return utils.JSONError(c, http.StatusBadRequest, err.Error())
	}

	return utils.JSONSuccess(c, http.StatusCreated, result)
}

func (ctrl *LeaveController) GetMyLeaveRequests(c *fiber.Ctx) error {
	employeeID := c.Locals(constants.ContextUid).(string)
	companyID := c.Locals(constants.ContextCompanyId).(string)

	requests, err := ctrl.leaveService.GetLeaveRequestsByEmployee(c.Context(), employeeID, companyID)
	if err != nil {
		ctrl.logger.Error("get leave requests failed", zap.Error(err))
		return utils.JSONError(c, http.StatusInternalServerError, err.Error())
	}

	return utils.JSONSuccess(c, http.StatusOK, requests)
}

func (ctrl *LeaveController) GetLeaveBalances(c *fiber.Ctx) error {
	employeeID := c.Locals(constants.ContextUid).(string)
	companyID := c.Locals(constants.ContextCompanyId).(string)
	year := c.QueryInt("year", time.Now().Year())

	balances, err := ctrl.leaveService.GetLeaveBalances(c.Context(), employeeID, year, companyID)
	if err != nil {
		ctrl.logger.Error("get leave balances failed", zap.Error(err))
		return utils.JSONError(c, http.StatusInternalServerError, err.Error())
	}

	return utils.JSONSuccess(c, http.StatusOK, balances)
}

func (ctrl *LeaveController) ApproveLeaveRequest(c *fiber.Ctx) error {
	var req struct {
		RequestID string `json:"request_id" validate:"required"`
	}

	if err := c.BodyParser(&req); err != nil {
		return utils.JSONFail(c, http.StatusBadRequest, "invalid request")
	}

	approverID := c.Locals(constants.ContextUid).(string)
	companyID := c.Locals(constants.ContextCompanyId).(string)

	err := ctrl.leaveService.ApproveLeaveRequest(c.Context(), req.RequestID, approverID, companyID)
	if err != nil {
		ctrl.logger.Error("approve leave request failed", zap.Error(err))
		return utils.JSONError(c, http.StatusBadRequest, err.Error())
	}

	return utils.JSONSuccess(c, http.StatusOK, map[string]string{"status": "approved"})
}

func (ctrl *LeaveController) RejectLeaveRequest(c *fiber.Ctx) error {
	var req struct {
		RequestID string `json:"request_id" validate:"required"`
	}

	if err := c.BodyParser(&req); err != nil {
		return utils.JSONFail(c, http.StatusBadRequest, "invalid request")
	}

	approverID := c.Locals(constants.ContextUid).(string)
	companyID := c.Locals(constants.ContextCompanyId).(string)

	err := ctrl.leaveService.RejectLeaveRequest(c.Context(), req.RequestID, approverID, companyID)
	if err != nil {
		ctrl.logger.Error("reject leave request failed", zap.Error(err))
		return utils.JSONError(c, http.StatusBadRequest, err.Error())
	}

	return utils.JSONSuccess(c, http.StatusOK, map[string]string{"status": "rejected"})
}

func (ctrl *LeaveController) CancelLeaveRequest(c *fiber.Ctx) error {
	var req struct {
		RequestID string `json:"request_id" validate:"required"`
	}

	if err := c.BodyParser(&req); err != nil {
		return utils.JSONFail(c, http.StatusBadRequest, "invalid request")
	}

	employeeID := c.Locals(constants.ContextUid).(string)
	companyID := c.Locals(constants.ContextCompanyId).(string)

	err := ctrl.leaveService.CancelLeaveRequest(c.Context(), req.RequestID, employeeID, companyID)
	if err != nil {
		ctrl.logger.Error("cancel leave request failed", zap.Error(err))
		return utils.JSONError(c, http.StatusBadRequest, err.Error())
	}

	return utils.JSONSuccess(c, http.StatusOK, map[string]string{"status": "cancelled"})
}

func (ctrl *LeaveController) GetPendingForManager(c *fiber.Ctx) error {
	managerID := c.Locals(constants.ContextUid).(string)
	companyID := c.Locals(constants.ContextCompanyId).(string)

	requests, err := ctrl.leaveService.GetPendingLeaveRequestsForManager(c.Context(), managerID, companyID)
	if err != nil {
		ctrl.logger.Error("get pending leave requests failed", zap.Error(err))
		return utils.JSONError(c, http.StatusInternalServerError, err.Error())
	}

	return utils.JSONSuccess(c, http.StatusOK, requests)
}
