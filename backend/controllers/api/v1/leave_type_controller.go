package v1

import (
	"encoding/json"
	"net/http"

	"github.com/doug-martin/goqu/v9"
	"github.com/gofiber/fiber/v2"
	"go.uber.org/zap"
	"gopkg.in/go-playground/validator.v9"

	"github.com/employeepro/backend/constants"
	"github.com/employeepro/backend/models"
	"github.com/employeepro/backend/pkg/structs"
	"github.com/employeepro/backend/services"
	"github.com/employeepro/backend/utils"
)

type LeaveTypeController struct {
	leaveService *services.LeaveService
	logger       *zap.Logger
}

func NewLeaveTypeController(goqu *goqu.Database, logger *zap.Logger) (*LeaveTypeController, error) {
	leaveModel, err := models.InitLeaveModel(goqu)
	if err != nil {
		return nil, err
	}

	leaveSvc := services.NewLeaveService(&leaveModel, goqu, nil)

	return &LeaveTypeController{
		leaveService: leaveSvc,
		logger:       logger,
	}, nil
}

func (ctrl *LeaveTypeController) GetLeaveTypes(c *fiber.Ctx) error {
	companyID := c.Locals(constants.ContextCompanyId).(string)
	types, err := ctrl.leaveService.GetAllLeaveTypes(c.Context(), companyID)
	if err != nil {
		ctrl.logger.Error("get leave types failed", zap.Error(err))
		return utils.JSONError(c, http.StatusInternalServerError, err.Error())
	}

	return utils.JSONSuccess(c, http.StatusOK, types)
}

func (ctrl *LeaveTypeController) CreateLeaveType(c *fiber.Ctx) error {
	var req structs.ReqCreateLeaveType
	err := json.Unmarshal(c.Body(), &req)
	if err != nil {
		return utils.JSONFail(c, http.StatusBadRequest, err.Error())
	}

	validate := validator.New()
	err = validate.Struct(req)
	if err != nil {
		return utils.JSONFail(c, http.StatusBadRequest, utils.ValidatorErrorString(err))
	}

	companyID := c.Locals(constants.ContextCompanyId).(string)

	result, err := ctrl.leaveService.CreateLeaveType(c.Context(), models.LeaveType{
		Name:        req.Name,
		AnnualLimit: req.AnnualLimit,
		Description: req.Description,
	}, companyID)
	if err != nil {
		ctrl.logger.Error("create leave type failed", zap.Error(err))
		return utils.JSONError(c, http.StatusInternalServerError, err.Error())
	}

	return utils.JSONSuccess(c, http.StatusCreated, result)
}

func (ctrl *LeaveTypeController) UpdateLeaveType(c *fiber.Ctx) error {
	typeID := c.Params("id")

	var req structs.ReqUpdateLeaveType
	err := json.Unmarshal(c.Body(), &req)
	if err != nil {
		return utils.JSONFail(c, http.StatusBadRequest, err.Error())
	}

	companyID := c.Locals(constants.ContextCompanyId).(string)

	updates := map[string]interface{}{}
	if req.Name != "" {
		updates["name"] = req.Name
	}
	if req.AnnualLimit != nil {
		updates["annual_limit"] = *req.AnnualLimit
	}
	if req.Description != nil {
		updates["description"] = *req.Description
	}

	if len(updates) == 0 {
		return utils.JSONFail(c, http.StatusBadRequest, "no updates provided")
	}

	err = ctrl.leaveService.UpdateLeaveType(c.Context(), typeID, updates, companyID)
	if err != nil {
		ctrl.logger.Error("update leave type failed", zap.Error(err))
		return utils.JSONError(c, http.StatusInternalServerError, err.Error())
	}

	return utils.JSONSuccess(c, http.StatusOK, map[string]string{"status": "updated"})
}

func (ctrl *LeaveTypeController) DeleteLeaveType(c *fiber.Ctx) error {
	typeID := c.Params("id")
	companyID := c.Locals(constants.ContextCompanyId).(string)

	err := ctrl.leaveService.DeleteLeaveType(c.Context(), typeID, companyID)
	if err != nil {
		ctrl.logger.Error("delete leave type failed", zap.Error(err))
		return utils.JSONError(c, http.StatusInternalServerError, err.Error())
	}

	return utils.JSONSuccess(c, http.StatusOK, map[string]string{"status": "deleted"})
}
