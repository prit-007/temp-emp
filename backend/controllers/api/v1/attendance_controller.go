package v1

import (
	"net/http"

	"github.com/doug-martin/goqu/v9"
	"github.com/gofiber/fiber/v2"
	"github.com/redis/go-redis/v9"
	"go.uber.org/zap"

	"github.com/employeepro/backend/constants"
	"github.com/employeepro/backend/models"
	"github.com/employeepro/backend/pkg/events"
	"github.com/employeepro/backend/pkg/structs"
	"github.com/employeepro/backend/services"
	"github.com/employeepro/backend/utils"
)

type AttendanceController struct {
	attendanceService *services.AttendanceService
	logger            *zap.Logger
}

func NewAttendanceController(goqu *goqu.Database, logger *zap.Logger, redisClient *redis.Client, events *events.Events) (*AttendanceController, error) {
	attendanceModel, err := models.InitAttendanceModel(goqu)
	if err != nil {
		return nil, err
	}

	attendanceSvc := services.NewAttendanceService(&attendanceModel, goqu, redisClient, events)

	return &AttendanceController{
		attendanceService: attendanceSvc,
		logger:            logger,
	}, nil
}

func (ctrl *AttendanceController) PunchIn(c *fiber.Ctx) error {
	var req structs.ReqPunchIn
	if err := c.BodyParser(&req); err != nil {
		return utils.JSONFail(c, http.StatusBadRequest, "invalid request")
	}

	employeeID := req.EmployeeID
	if employeeID == "" {
		employeeID = c.Locals(constants.ContextUid).(string)
	}

	companyID := c.Locals(constants.ContextCompanyId).(string)

	eventID, err := ctrl.attendanceService.PunchIn(c.Context(), employeeID, companyID)
	if err != nil {
		ctrl.logger.Error("punch in failed", zap.Error(err))
		return utils.JSONError(c, http.StatusInternalServerError, err.Error())
	}

	return utils.JSONSuccess(c, http.StatusOK, map[string]interface{}{
		"status":   "punched_in",
		"event_id": eventID,
	})
}

func (ctrl *AttendanceController) PunchOut(c *fiber.Ctx) error {
	var req structs.ReqPunchOut
	if err := c.BodyParser(&req); err != nil {
		return utils.JSONFail(c, http.StatusBadRequest, "invalid request")
	}

	employeeID := req.EmployeeID
	if employeeID == "" {
		employeeID = c.Locals(constants.ContextUid).(string)
	}

	companyID := c.Locals(constants.ContextCompanyId).(string)

	eventID, err := ctrl.attendanceService.PunchOut(c.Context(), employeeID, companyID)
	if err != nil {
		ctrl.logger.Error("punch out failed", zap.Error(err))
		return utils.JSONError(c, http.StatusInternalServerError, err.Error())
	}

	return utils.JSONSuccess(c, http.StatusOK, map[string]interface{}{
		"status":   "punched_out",
		"event_id": eventID,
	})
}

func (ctrl *AttendanceController) GetSummary(c *fiber.Ctx) error {
	employeeID := c.Query("employee_id")
	date := c.Query("date")

	if employeeID == "" || date == "" {
		return utils.JSONFail(c, http.StatusBadRequest, "employee_id and date are required")
	}

	companyID := c.Locals(constants.ContextCompanyId).(string)

	summary, err := ctrl.attendanceService.GetDailySummary(c.Context(), employeeID, date, companyID)
	if err != nil {
		ctrl.logger.Error("get summary failed", zap.Error(err))
		return utils.JSONError(c, http.StatusInternalServerError, err.Error())
	}

	return utils.JSONSuccess(c, http.StatusOK, summary)
}
