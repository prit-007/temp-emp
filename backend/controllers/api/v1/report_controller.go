package v1

import (
	"net/http"
	"time"

	"github.com/doug-martin/goqu/v9"
	"github.com/gofiber/fiber/v2"
	"go.uber.org/zap"

	"github.com/employeepro/backend/constants"
	"github.com/employeepro/backend/models"
	"github.com/employeepro/backend/services"
	"github.com/employeepro/backend/utils"
)

type ReportController struct {
	reportService *services.ReportService
	logger        *zap.Logger
}

func NewReportController(goqu *goqu.Database, logger *zap.Logger) (*ReportController, error) {
	reportModel, err := models.InitReportModel(goqu)
	if err != nil {
		return nil, err
	}

	reportSvc := services.NewReportService(&reportModel, goqu)

	return &ReportController{
		reportService: reportSvc,
		logger:        logger,
	}, nil
}

func (ctrl *ReportController) GetCompanySummary(c *fiber.Ctx) error {
	companyID := c.Locals(constants.ContextCompanyId).(string)

	summary, err := ctrl.reportService.GetCompanySummary(c.Context(), companyID)
	if err != nil {
		ctrl.logger.Error("get company summary failed", zap.Error(err))
		return utils.JSONError(c, http.StatusInternalServerError, err.Error())
	}

	return utils.JSONSuccess(c, http.StatusOK, summary)
}

func (ctrl *ReportController) GetAttendanceReport(c *fiber.Ctx) error {
	companyID := c.Locals(constants.ContextCompanyId).(string)
	startDate := c.Query("start_date", time.Now().AddDate(0, -1, 0).Format("2006-01-02"))
	endDate := c.Query("end_date", time.Now().Format("2006-01-02"))

	reports, err := ctrl.reportService.GetAttendanceReport(c.Context(), companyID, startDate, endDate)
	if err != nil {
		ctrl.logger.Error("get attendance report failed", zap.Error(err))
		return utils.JSONError(c, http.StatusInternalServerError, err.Error())
	}

	return utils.JSONSuccess(c, http.StatusOK, reports)
}

func (ctrl *ReportController) GetLeaveReport(c *fiber.Ctx) error {
	companyID := c.Locals(constants.ContextCompanyId).(string)
	year := c.QueryInt("year", time.Now().Year())

	reports, err := ctrl.reportService.GetLeaveReport(c.Context(), companyID, year)
	if err != nil {
		ctrl.logger.Error("get leave report failed", zap.Error(err))
		return utils.JSONError(c, http.StatusInternalServerError, err.Error())
	}

	return utils.JSONSuccess(c, http.StatusOK, reports)
}

func (ctrl *ReportController) GetPayrollReport(c *fiber.Ctx) error {
	companyID := c.Locals(constants.ContextCompanyId).(string)
	month := c.Query("month", time.Now().Format("2006-01"))

	reports, err := ctrl.reportService.GetPayrollReport(c.Context(), companyID, month)
	if err != nil {
		ctrl.logger.Error("get payroll report failed", zap.Error(err))
		return utils.JSONError(c, http.StatusInternalServerError, err.Error())
	}

	return utils.JSONSuccess(c, http.StatusOK, reports)
}
