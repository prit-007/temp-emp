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

type LocationController struct {
	locationService    *services.LocationService
	companySettingsSvc *services.CompanySettingsService
	logger             *zap.Logger
}

func NewLocationController(goqu *goqu.Database, logger *zap.Logger) (*LocationController, error) {
	locationModel, err := models.InitLocationModel(goqu)
	if err != nil {
		return nil, err
	}

	branchModel, err := models.InitBranchModel(goqu)
	if err != nil {
		return nil, err
	}

	userModel, err := models.InitUserModel(goqu)
	if err != nil {
		return nil, err
	}

	settingsModel, err := models.InitCompanySettingsModel(goqu)
	if err != nil {
		return nil, err
	}

	locationSvc := services.NewLocationService(&locationModel, &branchModel, &userModel, goqu)
	settingsSvc := services.NewCompanySettingsService(&settingsModel, nil, nil, nil, nil, goqu)

	return &LocationController{
		locationService:    locationSvc,
		companySettingsSvc: settingsSvc,
		logger:             logger,
	}, nil
}

func (ctrl *LocationController) PingLocation(c *fiber.Ctx) error {
	var req struct {
		Latitude  float64 `json:"latitude"`
		Longitude float64 `json:"longitude"`
		Accuracy  float64 `json:"accuracy"`
	}

	if err := c.BodyParser(&req); err != nil {
		return utils.JSONFail(c, http.StatusBadRequest, "invalid request")
	}

	employeeID := c.Locals(constants.ContextUid).(string)
	companyID := c.Locals(constants.ContextCompanyId).(string)

	geofenceMode := "strict"
	settings, err := ctrl.companySettingsSvc.GetSettings(c.Context(), companyID)
	if err == nil && settings.GeofenceMode != "" {
		geofenceMode = settings.GeofenceMode
	}

	isGeofenceStrict := geofenceMode == "strict"

	// Validate location against geofence rules
	validationResult, err := ctrl.locationService.ValidateLocationWithGeofence(c.Context(), employeeID, companyID, req.Latitude, req.Longitude, isGeofenceStrict)
	if err != nil {
		ctrl.logger.Error("geofence validation failed", zap.Error(err))
		return utils.JSONError(c, http.StatusBadRequest, err.Error())
	}

	// If geofence validation failed in strict mode, reject the request
	if !validationResult.IsValid && isGeofenceStrict {
		return utils.JSONFail(c, http.StatusForbidden, validationResult.Message)
	}

	ping := models.LocationPing{
		EmployeeID: employeeID,
		Latitude:   req.Latitude,
		Longitude:  req.Longitude,
		Accuracy:   req.Accuracy,
		Timestamp:  time.Now(),
	}

	result, err := ctrl.locationService.RecordLocation(c.Context(), ping, companyID)
	if err != nil {
		ctrl.logger.Error("record location failed", zap.Error(err))
		return utils.JSONError(c, http.StatusInternalServerError, err.Error())
	}

	// Return location with geofence warning if applicable
	response := map[string]interface{}{
		"location": result,
		"is_valid": validationResult.IsValid,
		"message":  validationResult.Message,
		"branch":   validationResult.BranchName,
		"distance": validationResult.Distance,
	}

	if !validationResult.IsValid && !isGeofenceStrict {
		response["warning"] = true
	}

	return utils.JSONSuccess(c, http.StatusOK, response)
}

func (ctrl *LocationController) GetMyLocation(c *fiber.Ctx) error {
	employeeID := c.Locals(constants.ContextUid).(string)
	companyID := c.Locals(constants.ContextCompanyId).(string)

	ping, err := ctrl.locationService.GetLatestLocation(c.Context(), employeeID, companyID)
	if err != nil {
		ctrl.logger.Error("get location failed", zap.Error(err))
		return utils.JSONError(c, http.StatusInternalServerError, err.Error())
	}

	return utils.JSONSuccess(c, http.StatusOK, ping)
}

func (ctrl *LocationController) GetActiveLocations(c *fiber.Ctx) error {
	var req struct {
		EmployeeIDs []string `json:"employee_ids"`
	}

	if err := c.BodyParser(&req); err != nil {
		return utils.JSONFail(c, http.StatusBadRequest, "invalid request")
	}

	if len(req.EmployeeIDs) == 0 {
		return utils.JSONFail(c, http.StatusBadRequest, "employee_ids required")
	}

	companyID := c.Locals(constants.ContextCompanyId).(string)

	pings, err := ctrl.locationService.GetActiveEmployeeLocations(c.Context(), req.EmployeeIDs, companyID)
	if err != nil {
		ctrl.logger.Error("get active locations failed", zap.Error(err))
		return utils.JSONError(c, http.StatusInternalServerError, err.Error())
	}

	return utils.JSONSuccess(c, http.StatusOK, pings)
}

func (ctrl *LocationController) GetLocationHistory(c *fiber.Ctx) error {
	employeeID := c.Params("id")
	companyID := c.Locals(constants.ContextCompanyId).(string)
	sinceStr := c.Query("since")

	var since time.Time
	var err error
	if sinceStr != "" {
		since, err = time.Parse(time.RFC3339, sinceStr)
		if err != nil {
			return utils.JSONFail(c, http.StatusBadRequest, "invalid since format, use RFC3339")
		}
	} else {
		since = time.Now().Add(-24 * time.Hour)
	}

	pings, err := ctrl.locationService.GetEmployeeLocationHistory(c.Context(), employeeID, since, companyID)
	if err != nil {
		ctrl.logger.Error("get location history failed", zap.Error(err))
		return utils.JSONError(c, http.StatusInternalServerError, err.Error())
	}

	return utils.JSONSuccess(c, http.StatusOK, pings)
}
