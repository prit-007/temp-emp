package v1

import (
	"net/http"

	"github.com/doug-martin/goqu/v9"
	"github.com/gofiber/fiber/v2"
	"go.uber.org/zap"
	"gopkg.in/go-playground/validator.v9"

	"github.com/employeepro/backend/constants"
	"github.com/employeepro/backend/models"
	"github.com/employeepro/backend/services"
	"github.com/employeepro/backend/utils"
)

type CompanySettingsController struct {
	settingsService *services.CompanySettingsService
	logger          *zap.Logger
}

func NewCompanySettingsController(goqu *goqu.Database, logger *zap.Logger) (*CompanySettingsController, error) {
	settingsModel, _ := models.InitCompanySettingsModel(goqu)
	shiftModel, _ := models.InitShiftModel(goqu)
	overtimeModel, _ := models.InitOvertimeModel(goqu)
	branchModel, _ := models.InitBranchModel(goqu)
	orgUnitModel, _ := models.InitOrgUnitModel(goqu)

	svc := services.NewCompanySettingsService(&settingsModel, &shiftModel, &overtimeModel, &branchModel, &orgUnitModel, goqu)

	return &CompanySettingsController{
		settingsService: svc,
		logger:          logger,
	}, nil
}

func (ctrl *CompanySettingsController) GetSettings(c *fiber.Ctx) error {
	companyID := c.Locals(constants.ContextCompanyId).(string)

	settings, err := ctrl.settingsService.GetSettings(c.Context(), companyID)
	if err != nil {
		ctrl.logger.Error("get settings failed", zap.Error(err))
		return utils.JSONError(c, http.StatusInternalServerError, err.Error())
	}

	return utils.JSONSuccess(c, http.StatusOK, settings)
}

func (ctrl *CompanySettingsController) UpdateSettings(c *fiber.Ctx) error {
	companyID := c.Locals(constants.ContextCompanyId).(string)

	var req map[string]interface{}
	if err := c.BodyParser(&req); err != nil {
		return utils.JSONFail(c, http.StatusBadRequest, "invalid request")
	}

	err := ctrl.settingsService.UpdateSettings(c.Context(), companyID, req)
	if err != nil {
		ctrl.logger.Error("update settings failed", zap.Error(err))
		return utils.JSONError(c, http.StatusInternalServerError, err.Error())
	}

	return utils.JSONSuccess(c, http.StatusOK, map[string]string{"status": "updated"})
}

func (ctrl *CompanySettingsController) GetIndustryDefaults(c *fiber.Ctx) error {
	industry := c.Params("industry", "it")
	defaults := services.GetIndustryDefaults(industry)
	return utils.JSONSuccess(c, http.StatusOK, defaults)
}

// Shift endpoints

func (ctrl *CompanySettingsController) GetShifts(c *fiber.Ctx) error {
	companyID := c.Locals(constants.ContextCompanyId).(string)

	shifts, err := ctrl.settingsService.GetShifts(c.Context(), companyID)
	if err != nil {
		ctrl.logger.Error("get shifts failed", zap.Error(err))
		return utils.JSONError(c, http.StatusInternalServerError, err.Error())
	}

	return utils.JSONSuccess(c, http.StatusOK, shifts)
}

func (ctrl *CompanySettingsController) CreateShift(c *fiber.Ctx) error {
	var req struct {
		Name           string `json:"name" validate:"required"`
		Code           string `json:"code" validate:"required"`
		StartTime      string `json:"start_time" validate:"required"`
		EndTime        string `json:"end_time" validate:"required"`
		GracePeriodMin int    `json:"grace_period_minutes"`
		Color          string `json:"color"`
		Description    string `json:"description"`
	}

	if err := c.BodyParser(&req); err != nil {
		return utils.JSONFail(c, http.StatusBadRequest, "invalid request")
	}

	validate := validator.New()
	if err := validate.Struct(req); err != nil {
		return utils.JSONFail(c, http.StatusBadRequest, utils.ValidatorErrorString(err))
	}

	shift := models.Shift{
		CompanyID:      c.Locals(constants.ContextCompanyId).(string),
		Name:           req.Name,
		Code:           req.Code,
		StartTime:      req.StartTime,
		EndTime:        req.EndTime,
		GracePeriodMin: req.GracePeriodMin,
		Color:          req.Color,
		Description:    req.Description,
	}

	result, err := ctrl.settingsService.CreateShift(c.Context(), shift)
	if err != nil {
		ctrl.logger.Error("create shift failed", zap.Error(err))
		return utils.JSONError(c, http.StatusInternalServerError, err.Error())
	}

	return utils.JSONSuccess(c, http.StatusCreated, result)
}

func (ctrl *CompanySettingsController) UpdateShift(c *fiber.Ctx) error {
	shiftID := c.Params("id")

	var req map[string]interface{}
	if err := c.BodyParser(&req); err != nil {
		return utils.JSONFail(c, http.StatusBadRequest, "invalid request")
	}

	delete(req, "id")
	delete(req, "company_id")

	err := ctrl.settingsService.UpdateShift(c.Context(), shiftID, req)
	if err != nil {
		ctrl.logger.Error("update shift failed", zap.Error(err))
		return utils.JSONError(c, http.StatusInternalServerError, err.Error())
	}

	return utils.JSONSuccess(c, http.StatusOK, map[string]string{"status": "updated"})
}

func (ctrl *CompanySettingsController) DeleteShift(c *fiber.Ctx) error {
	shiftID := c.Params("id")

	err := ctrl.settingsService.DeleteShift(c.Context(), shiftID)
	if err != nil {
		ctrl.logger.Error("delete shift failed", zap.Error(err))
		return utils.JSONError(c, http.StatusInternalServerError, err.Error())
	}

	return utils.JSONSuccess(c, http.StatusOK, map[string]string{"status": "deleted"})
}

// Overtime endpoints

func (ctrl *CompanySettingsController) GetOvertime(c *fiber.Ctx) error {
	companyID := c.Locals(constants.ContextCompanyId).(string)
	employeeID := c.Query("employee_id")

	if employeeID != "" {
		startDate := c.Query("start_date")
		endDate := c.Query("end_date")
		records, err := ctrl.settingsService.GetOvertimeByEmployee(c.Context(), employeeID, startDate, endDate)
		if err != nil {
			ctrl.logger.Error("get overtime failed", zap.Error(err))
			return utils.JSONError(c, http.StatusInternalServerError, err.Error())
		}
		return utils.JSONSuccess(c, http.StatusOK, records)
	}

	records, err := ctrl.settingsService.GetPendingOvertime(c.Context(), companyID)
	if err != nil {
		ctrl.logger.Error("get pending overtime failed", zap.Error(err))
		return utils.JSONError(c, http.StatusInternalServerError, err.Error())
	}

	return utils.JSONSuccess(c, http.StatusOK, records)
}

func (ctrl *CompanySettingsController) CreateOvertime(c *fiber.Ctx) error {
	var req struct {
		EmployeeID     string  `json:"employee_id" validate:"required"`
		Date           string  `json:"date" validate:"required"`
		Hours          float64 `json:"hours" validate:"required,gt=0"`
		Type           string  `json:"type"`
		RateMultiplier float64 `json:"rate_multiplier"`
		Notes          string  `json:"notes"`
	}

	if err := c.BodyParser(&req); err != nil {
		return utils.JSONFail(c, http.StatusBadRequest, "invalid request")
	}

	validate := validator.New()
	if err := validate.Struct(req); err != nil {
		return utils.JSONFail(c, http.StatusBadRequest, utils.ValidatorErrorString(err))
	}

	if req.Type == "" {
		req.Type = "regular"
	}
	if req.RateMultiplier == 0 {
		req.RateMultiplier = 1.5
	}

	record := models.OvertimeRecord{
		EmployeeID:     req.EmployeeID,
		CompanyID:      c.Locals(constants.ContextCompanyId).(string),
		Hours:          req.Hours,
		Type:           req.Type,
		RateMultiplier: req.RateMultiplier,
		Notes:          req.Notes,
	}

	result, err := ctrl.settingsService.CreateOvertime(c.Context(), record)
	if err != nil {
		ctrl.logger.Error("create overtime failed", zap.Error(err))
		return utils.JSONError(c, http.StatusInternalServerError, err.Error())
	}

	return utils.JSONSuccess(c, http.StatusCreated, result)
}

func (ctrl *CompanySettingsController) ApproveOvertime(c *fiber.Ctx) error {
	overtimeID := c.Params("id")
	approvedBy := c.Locals(constants.ContextUid).(string)

	err := ctrl.settingsService.ApproveOvertime(c.Context(), overtimeID, approvedBy)
	if err != nil {
		ctrl.logger.Error("approve overtime failed", zap.Error(err))
		return utils.JSONError(c, http.StatusInternalServerError, err.Error())
	}

	return utils.JSONSuccess(c, http.StatusOK, map[string]string{"status": "approved"})
}

func (ctrl *CompanySettingsController) RejectOvertime(c *fiber.Ctx) error {
	overtimeID := c.Params("id")

	err := ctrl.settingsService.RejectOvertime(c.Context(), overtimeID)
	if err != nil {
		ctrl.logger.Error("reject overtime failed", zap.Error(err))
		return utils.JSONError(c, http.StatusInternalServerError, err.Error())
	}

	return utils.JSONSuccess(c, http.StatusOK, map[string]string{"status": "rejected"})
}

// Branch endpoints

func (ctrl *CompanySettingsController) GetBranches(c *fiber.Ctx) error {
	companyID := c.Locals(constants.ContextCompanyId).(string)

	branches, err := ctrl.settingsService.GetBranches(c.Context(), companyID)
	if err != nil {
		ctrl.logger.Error("get branches failed", zap.Error(err))
		return utils.JSONError(c, http.StatusInternalServerError, err.Error())
	}

	return utils.JSONSuccess(c, http.StatusOK, branches)
}

func (ctrl *CompanySettingsController) CreateBranch(c *fiber.Ctx) error {
	var req struct {
		Name           string  `json:"name" validate:"required"`
		Code           string  `json:"code"`
		Address        string  `json:"address"`
		City           string  `json:"city"`
		State          string  `json:"state"`
		Country        string  `json:"country"`
		Phone          string  `json:"phone"`
		Email          string  `json:"email"`
		ManagerID      string  `json:"manager_id"`
		Latitude       float64 `json:"latitude"`
		Longitude      float64 `json:"longitude"`
		RadiusMeters   float64 `json:"radius_meters"`
		IsHeadquarters bool    `json:"is_headquarters"`
	}

	if err := c.BodyParser(&req); err != nil {
		return utils.JSONFail(c, http.StatusBadRequest, "invalid request")
	}

	validate := validator.New()
	if err := validate.Struct(req); err != nil {
		return utils.JSONFail(c, http.StatusBadRequest, utils.ValidatorErrorString(err))
	}

	if req.RadiusMeters == 0 {
		req.RadiusMeters = 100
	}

	branch := models.Branch{
		CompanyID:      c.Locals(constants.ContextCompanyId).(string),
		Name:           req.Name,
		Code:           req.Code,
		Address:        req.Address,
		City:           req.City,
		State:          req.State,
		Country:        req.Country,
		Phone:          req.Phone,
		Email:          req.Email,
		ManagerID:      nil,
		Latitude:       req.Latitude,
		Longitude:      req.Longitude,
		RadiusMeters:   req.RadiusMeters,
		IsHeadquarters: req.IsHeadquarters,
	}
	if req.ManagerID != "" {
		branch.ManagerID = &req.ManagerID
	}

	result, err := ctrl.settingsService.CreateBranch(c.Context(), branch)
	if err != nil {
		ctrl.logger.Error("create branch failed", zap.Error(err))
		return utils.JSONError(c, http.StatusInternalServerError, err.Error())
	}

	return utils.JSONSuccess(c, http.StatusCreated, result)
}

func (ctrl *CompanySettingsController) UpdateBranch(c *fiber.Ctx) error {
	branchID := c.Params("id")

	var req map[string]interface{}
	if err := c.BodyParser(&req); err != nil {
		return utils.JSONFail(c, http.StatusBadRequest, "invalid request")
	}

	delete(req, "id")
	delete(req, "company_id")

	err := ctrl.settingsService.UpdateBranch(c.Context(), branchID, req)
	if err != nil {
		ctrl.logger.Error("update branch failed", zap.Error(err))
		return utils.JSONError(c, http.StatusInternalServerError, err.Error())
	}

	return utils.JSONSuccess(c, http.StatusOK, map[string]string{"status": "updated"})
}

func (ctrl *CompanySettingsController) DeleteBranch(c *fiber.Ctx) error {
	branchID := c.Params("id")

	err := ctrl.settingsService.DeleteBranch(c.Context(), branchID)
	if err != nil {
		ctrl.logger.Error("delete branch failed", zap.Error(err))
		return utils.JSONError(c, http.StatusInternalServerError, err.Error())
	}

	return utils.JSONSuccess(c, http.StatusOK, map[string]string{"status": "deleted"})
}

// Org Unit endpoints

func (ctrl *CompanySettingsController) GetOrgTree(c *fiber.Ctx) error {
	companyID := c.Locals(constants.ContextCompanyId).(string)

	units, err := ctrl.settingsService.GetOrgTree(c.Context(), companyID)
	if err != nil {
		ctrl.logger.Error("get org tree failed", zap.Error(err))
		return utils.JSONError(c, http.StatusInternalServerError, err.Error())
	}

	return utils.JSONSuccess(c, http.StatusOK, units)
}

func (ctrl *CompanySettingsController) CreateOrgUnit(c *fiber.Ctx) error {
	var req struct {
		Name        string `json:"name" validate:"required"`
		ParentID    string `json:"parent_id"`
		UnitType    string `json:"unit_type"`
		ManagerID   string `json:"manager_id"`
		Description string `json:"description"`
	}

	if err := c.BodyParser(&req); err != nil {
		return utils.JSONFail(c, http.StatusBadRequest, "invalid request")
	}

	validate := validator.New()
	if err := validate.Struct(req); err != nil {
		return utils.JSONFail(c, http.StatusBadRequest, utils.ValidatorErrorString(err))
	}

	if req.UnitType == "" {
		req.UnitType = "department"
	}

	unit := models.OrgUnit{
		CompanyID:   c.Locals(constants.ContextCompanyId).(string),
		Name:        req.Name,
		ParentID:    nil,
		UnitType:    req.UnitType,
		ManagerID:   nil,
		Description: req.Description,
	}
	if req.ParentID != "" {
		unit.ParentID = &req.ParentID
	}
	if req.ManagerID != "" {
		unit.ManagerID = &req.ManagerID
	}

	result, err := ctrl.settingsService.CreateOrgUnit(c.Context(), unit)
	if err != nil {
		ctrl.logger.Error("create org unit failed", zap.Error(err))
		return utils.JSONError(c, http.StatusInternalServerError, err.Error())
	}

	return utils.JSONSuccess(c, http.StatusCreated, result)
}

func (ctrl *CompanySettingsController) UpdateOrgUnit(c *fiber.Ctx) error {
	unitID := c.Params("id")

	var req map[string]interface{}
	if err := c.BodyParser(&req); err != nil {
		return utils.JSONFail(c, http.StatusBadRequest, "invalid request")
	}

	delete(req, "id")
	delete(req, "company_id")

	err := ctrl.settingsService.UpdateOrgUnit(c.Context(), unitID, req)
	if err != nil {
		ctrl.logger.Error("update org unit failed", zap.Error(err))
		return utils.JSONError(c, http.StatusInternalServerError, err.Error())
	}

	return utils.JSONSuccess(c, http.StatusOK, map[string]string{"status": "updated"})
}

func (ctrl *CompanySettingsController) DeleteOrgUnit(c *fiber.Ctx) error {
	unitID := c.Params("id")

	err := ctrl.settingsService.DeleteOrgUnit(c.Context(), unitID)
	if err != nil {
		ctrl.logger.Error("delete org unit failed", zap.Error(err))
		return utils.JSONError(c, http.StatusInternalServerError, err.Error())
	}

	return utils.JSONSuccess(c, http.StatusOK, map[string]string{"status": "deleted"})
}
