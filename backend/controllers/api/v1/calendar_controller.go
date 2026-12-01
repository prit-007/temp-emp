package v1

import (
	"net/http"
	"time"

	"github.com/doug-martin/goqu/v9"
	"github.com/gofiber/fiber/v2"
	"go.uber.org/zap"
	"gopkg.in/go-playground/validator.v9"

	"github.com/employeepro/backend/constants"
	"github.com/employeepro/backend/models"
	"github.com/employeepro/backend/services"
	"github.com/employeepro/backend/utils"
)

type CalendarController struct {
	calendarService *services.CalendarService
	logger          *zap.Logger
}

func NewCalendarController(goqu *goqu.Database, logger *zap.Logger) (*CalendarController, error) {
	calendarModel, err := models.InitCalendarModel(goqu)
	if err != nil {
		return nil, err
	}

	calendarSvc := services.NewCalendarService(&calendarModel, goqu)

	return &CalendarController{
		calendarService: calendarSvc,
		logger:          logger,
	}, nil
}

func (ctrl *CalendarController) GetEvents(c *fiber.Ctx) error {
	companyID := c.Locals(constants.ContextCompanyId).(string)

	startStr := c.Query("start_date", time.Now().AddDate(0, -1, 0).Format("2006-01-02"))
	endStr := c.Query("end_date", time.Now().AddDate(0, 1, 0).Format("2006-01-02"))

	startDate, err := time.Parse("2006-01-02", startStr)
	if err != nil {
		return utils.JSONFail(c, http.StatusBadRequest, "invalid start_date format, use YYYY-MM-DD")
	}

	endDate, err := time.Parse("2006-01-02", endStr)
	if err != nil {
		return utils.JSONFail(c, http.StatusBadRequest, "invalid end_date format, use YYYY-MM-DD")
	}

	events, err := ctrl.calendarService.GetEvents(c.Context(), companyID, startDate, endDate)
	if err != nil {
		ctrl.logger.Error("get events failed", zap.Error(err))
		return utils.JSONError(c, http.StatusInternalServerError, err.Error())
	}

	return utils.JSONSuccess(c, http.StatusOK, events)
}

func (ctrl *CalendarController) CreateEvent(c *fiber.Ctx) error {
	var req struct {
		Title       string `json:"title" validate:"required"`
		Description string `json:"description"`
		EventType   string `json:"event_type" validate:"required"`
		StartDate   string `json:"start_date" validate:"required"`
		EndDate     string `json:"end_date"`
		IsAllDay    bool   `json:"is_all_day"`
		Color       string `json:"color"`
	}

	if err := c.BodyParser(&req); err != nil {
		return utils.JSONFail(c, http.StatusBadRequest, "invalid request")
	}

	validate := validator.New()
	if err := validate.Struct(req); err != nil {
		return utils.JSONFail(c, http.StatusBadRequest, utils.ValidatorErrorString(err))
	}

	startDate, err := time.Parse("2006-01-02", req.StartDate)
	if err != nil {
		return utils.JSONFail(c, http.StatusBadRequest, "invalid start_date format")
	}

	event := models.CalendarEvent{
		CompanyID:   c.Locals(constants.ContextCompanyId).(string),
		Title:       req.Title,
		Description: req.Description,
		EventType:   req.EventType,
		StartDate:   startDate,
		IsAllDay:    req.IsAllDay,
		Color:       req.Color,
		CreatedBy:   c.Locals(constants.ContextUid).(string),
	}

	if req.EndDate != "" {
		endDate, parseErr := time.Parse("2006-01-02", req.EndDate)
		if parseErr != nil {
			return utils.JSONFail(c, http.StatusBadRequest, "invalid end_date format")
		}
		event.EndDate = &endDate
	}

	result, err := ctrl.calendarService.CreateEvent(c.Context(), event)
	if err != nil {
		ctrl.logger.Error("create event failed", zap.Error(err))
		return utils.JSONError(c, http.StatusInternalServerError, err.Error())
	}

	return utils.JSONSuccess(c, http.StatusCreated, result)
}

func (ctrl *CalendarController) UpdateEvent(c *fiber.Ctx) error {
	eventID := c.Params("id")

	var req map[string]interface{}
	if err := c.BodyParser(&req); err != nil {
		return utils.JSONFail(c, http.StatusBadRequest, "invalid request")
	}

	delete(req, "id")
	delete(req, "company_id")
	delete(req, "created_at")

	err := ctrl.calendarService.UpdateEvent(c.Context(), eventID, req)
	if err != nil {
		ctrl.logger.Error("update event failed", zap.Error(err))
		return utils.JSONError(c, http.StatusInternalServerError, err.Error())
	}

	return utils.JSONSuccess(c, http.StatusOK, map[string]string{"status": "updated"})
}

func (ctrl *CalendarController) DeleteEvent(c *fiber.Ctx) error {
	eventID := c.Params("id")

	err := ctrl.calendarService.DeleteEvent(c.Context(), eventID)
	if err != nil {
		ctrl.logger.Error("delete event failed", zap.Error(err))
		return utils.JSONError(c, http.StatusInternalServerError, err.Error())
	}

	return utils.JSONSuccess(c, http.StatusOK, map[string]string{"status": "deleted"})
}

func (ctrl *CalendarController) GetReminders(c *fiber.Ctx) error {
	userID := c.Locals(constants.ContextUid).(string)

	reminders, err := ctrl.calendarService.GetUserReminders(c.Context(), userID)
	if err != nil {
		ctrl.logger.Error("get reminders failed", zap.Error(err))
		return utils.JSONError(c, http.StatusInternalServerError, err.Error())
	}

	return utils.JSONSuccess(c, http.StatusOK, reminders)
}

func (ctrl *CalendarController) CreateReminder(c *fiber.Ctx) error {
	var req struct {
		Title        string `json:"title" validate:"required"`
		Message      string `json:"message"`
		ReminderType string `json:"reminder_type" validate:"required"`
		ScheduledAt  string `json:"scheduled_at" validate:"required"`
		ReferenceID  string `json:"reference_id"`
	}

	if err := c.BodyParser(&req); err != nil {
		return utils.JSONFail(c, http.StatusBadRequest, "invalid request")
	}

	validate := validator.New()
	if err := validate.Struct(req); err != nil {
		return utils.JSONFail(c, http.StatusBadRequest, utils.ValidatorErrorString(err))
	}

	scheduledAt, err := time.Parse(time.RFC3339, req.ScheduledAt)
	if err != nil {
		return utils.JSONFail(c, http.StatusBadRequest, "invalid scheduled_at format, use RFC3339")
	}

	reminder := models.Reminder{
		CompanyID:    c.Locals(constants.ContextCompanyId).(string),
		UserID:       c.Locals(constants.ContextUid).(string),
		Title:        req.Title,
		Message:      req.Message,
		ReminderType: req.ReminderType,
		ScheduledAt:  scheduledAt,
		ReferenceID:  req.ReferenceID,
	}

	err = ctrl.calendarService.CreateReminder(c.Context(), reminder)
	if err != nil {
		ctrl.logger.Error("create reminder failed", zap.Error(err))
		return utils.JSONError(c, http.StatusInternalServerError, err.Error())
	}

	return utils.JSONSuccess(c, http.StatusCreated, map[string]string{"status": "reminder created"})
}

func (ctrl *CalendarController) MarkReminderRead(c *fiber.Ctx) error {
	reminderID := c.Params("id")

	err := ctrl.calendarService.MarkReminderRead(c.Context(), reminderID)
	if err != nil {
		ctrl.logger.Error("mark reminder read failed", zap.Error(err))
		return utils.JSONError(c, http.StatusInternalServerError, err.Error())
	}

	return utils.JSONSuccess(c, http.StatusOK, map[string]string{"status": "marked as read"})
}
