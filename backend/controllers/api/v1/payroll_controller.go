package v1

import (
	"net/http"

	"github.com/doug-martin/goqu/v9"
	"github.com/gofiber/fiber/v2"
	"go.uber.org/zap"

	"github.com/employeepro/backend/constants"
	"github.com/employeepro/backend/models"
	"github.com/employeepro/backend/services"
	"github.com/employeepro/backend/utils"
)

type PayrollController struct {
	payrollService *services.PayrollService
	logger         *zap.Logger
}

func NewPayrollController(goqu *goqu.Database, logger *zap.Logger) (*PayrollController, error) {
	payrollModel, err := models.InitPayrollModel(goqu)
	if err != nil {
		return nil, err
	}

	payrollSvc := services.NewPayrollService(&payrollModel, goqu)

	return &PayrollController{
		payrollService: payrollSvc,
		logger:         logger,
	}, nil
}

func (ctrl *PayrollController) GetLedger(c *fiber.Ctx) error {
	employeeID := c.Query("employee_id")
	month := c.Query("month")
	companyID := c.Locals(constants.ContextCompanyId).(string)

	if employeeID == "" || month == "" {
		return utils.JSONFail(c, http.StatusBadRequest, "employee_id and month are required")
	}

	entries, err := ctrl.payrollService.GetEmployeeLedger(c.Context(), employeeID, month, companyID)
	if err != nil {
		ctrl.logger.Error("get ledger failed", zap.Error(err))
		return utils.JSONError(c, http.StatusInternalServerError, err.Error())
	}

	return utils.JSONSuccess(c, http.StatusOK, entries)
}

func (ctrl *PayrollController) CreateEntry(c *fiber.Ctx) error {
	var entry models.PayrollLedgerEntry
	if err := c.BodyParser(&entry); err != nil {
		return utils.JSONFail(c, http.StatusBadRequest, "invalid request")
	}

	companyID := c.Locals(constants.ContextCompanyId).(string)

	result, err := ctrl.payrollService.CreateLedgerEntry(c.Context(), entry, companyID)
	if err != nil {
		ctrl.logger.Error("create ledger entry failed", zap.Error(err))
		return utils.JSONError(c, http.StatusInternalServerError, err.Error())
	}

	return utils.JSONSuccess(c, http.StatusCreated, result)
}

func (ctrl *PayrollController) ApproveEntry(c *fiber.Ctx) error {
	var req struct {
		EntryID string `json:"entry_id"`
	}
	if err := c.BodyParser(&req); err != nil {
		return utils.JSONFail(c, http.StatusBadRequest, "invalid request")
	}

	approverID := c.Locals(constants.ContextUid).(string)
	companyID := c.Locals(constants.ContextCompanyId).(string)

	err := ctrl.payrollService.ApproveLedgerEntry(c.Context(), req.EntryID, approverID, companyID)
	if err != nil {
		ctrl.logger.Error("approve ledger entry failed", zap.Error(err))
		return utils.JSONError(c, http.StatusInternalServerError, err.Error())
	}

	return utils.JSONSuccess(c, http.StatusOK, map[string]string{"status": "approved"})
}

func (ctrl *PayrollController) ReverseEntry(c *fiber.Ctx) error {
	var req struct {
		EntryID string `json:"entry_id"`
		Reason  string `json:"reason"`
	}
	if err := c.BodyParser(&req); err != nil {
		return utils.JSONFail(c, http.StatusBadRequest, "invalid request")
	}

	approverID := c.Locals(constants.ContextUid).(string)
	companyID := c.Locals(constants.ContextCompanyId).(string)

	err := ctrl.payrollService.ReverseLedgerEntry(c.Context(), req.EntryID, req.Reason, approverID, companyID)
	if err != nil {
		ctrl.logger.Error("reverse ledger entry failed", zap.Error(err))
		return utils.JSONError(c, http.StatusInternalServerError, err.Error())
	}

	return utils.JSONSuccess(c, http.StatusOK, map[string]string{"status": "reversed"})
}
