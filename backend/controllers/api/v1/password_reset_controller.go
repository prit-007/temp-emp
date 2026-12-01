package v1

import (
	"encoding/json"
	"net/http"

	"github.com/doug-martin/goqu/v9"
	"github.com/gofiber/fiber/v2"
	"go.uber.org/zap"
	"gopkg.in/go-playground/validator.v9"

	"github.com/employeepro/backend/models"
	"github.com/employeepro/backend/pkg/structs"
	"github.com/employeepro/backend/services"
	"github.com/employeepro/backend/utils"
)

type PasswordResetController struct {
	resetService *services.PasswordResetService
	logger       *zap.Logger
}

func NewPasswordResetController(goqu *goqu.Database, logger *zap.Logger) (*PasswordResetController, error) {
	resetModel, err := models.InitPasswordResetModel(goqu)
	if err != nil {
		return nil, err
	}
	userModel, err := models.InitUserModel(goqu)
	if err != nil {
		return nil, err
	}
	resetSvc := services.NewPasswordResetService(&resetModel, &userModel)
	return &PasswordResetController{
		resetService: resetSvc,
		logger:       logger,
	}, nil
}

func (ctrl *PasswordResetController) RequestReset(c *fiber.Ctx) error {
	var req structs.ReqPasswordReset
	err := json.Unmarshal(c.Body(), &req)
	if err != nil {
		return utils.JSONFail(c, http.StatusBadRequest, err.Error())
	}

	validate := validator.New()
	err = validate.Struct(req)
	if err != nil {
		return utils.JSONFail(c, http.StatusBadRequest, utils.ValidatorErrorString(err))
	}

	token, err := ctrl.resetService.RequestReset(req.Email)
	if err != nil {
		ctrl.logger.Error("error requesting password reset", zap.Error(err))
		return utils.JSONError(c, http.StatusInternalServerError, "error requesting password reset")
	}

	return utils.JSONSuccess(c, http.StatusOK, fiber.Map{
		"message": "If an account with that email exists, a reset link has been generated.",
		"token":   token,
	})
}

func (ctrl *PasswordResetController) ResetPassword(c *fiber.Ctx) error {
	var req structs.ReqResetPassword
	err := json.Unmarshal(c.Body(), &req)
	if err != nil {
		return utils.JSONFail(c, http.StatusBadRequest, err.Error())
	}

	validate := validator.New()
	err = validate.Struct(req)
	if err != nil {
		return utils.JSONFail(c, http.StatusBadRequest, utils.ValidatorErrorString(err))
	}

	err = ctrl.resetService.ResetPassword(req.Token, req.NewPassword)
	if err != nil {
		ctrl.logger.Error("error resetting password", zap.Error(err))
		return utils.JSONError(c, http.StatusBadRequest, err.Error())
	}

	return utils.JSONSuccess(c, http.StatusOK, fiber.Map{
		"message": "Password reset successfully.",
	})
}
