package v1

import (
	"database/sql"
	"encoding/json"
	"errors"
	"net/http"
	"time"

	"github.com/doug-martin/goqu/v9"
	"github.com/gofiber/fiber/v2"
	"go.uber.org/zap"
	"gopkg.in/go-playground/validator.v9"

	"github.com/employeepro/backend/config"
	"github.com/employeepro/backend/constants"
	"github.com/employeepro/backend/models"
	"github.com/employeepro/backend/pkg/jwt"
	"github.com/employeepro/backend/pkg/structs"
	"github.com/employeepro/backend/services"
	"github.com/employeepro/backend/utils"
)

type AuthController struct {
	userService    *services.UserService
	companyService *services.CompanyService
	logger         *zap.Logger
	config         config.AppConfig
}

func NewAuthController(goqu *goqu.Database, logger *zap.Logger, config config.AppConfig) (*AuthController, error) {
	userModel, err := models.InitUserModel(goqu)
	if err != nil {
		return nil, err
	}
	userSvc := services.NewUserService(&userModel)

	companyModel, err := models.InitCompanyModel(goqu)
	if err != nil {
		return nil, err
	}
	companySvc := services.NewCompanyService(&companyModel, &userModel)

	return &AuthController{
		userService:    userSvc,
		companyService: companySvc,
		logger:         logger,
		config:         config,
	}, nil
}

func (ctrl *AuthController) DoAuth(c *fiber.Ctx) error {
	var reqLogin structs.ReqLoginUser

	err := json.Unmarshal(c.Body(), &reqLogin)
	if err != nil {
		return utils.JSONError(c, http.StatusBadRequest, err.Error())
	}

	validate := validator.New()
	err = validate.Struct(reqLogin)
	if err != nil {
		return utils.JSONFail(c, http.StatusBadRequest, utils.ValidatorErrorString(err))
	}

	user, err := ctrl.userService.Authenticate(reqLogin.Email, reqLogin.Password)
	if err != nil {
		if errors.Is(err, sql.ErrNoRows) {
			return utils.JSONFail(c, http.StatusUnauthorized, constants.InvalidCredentials)
		}
		ctrl.logger.Error("error while authenticate", zap.Error(err), zap.Any("email", reqLogin.Email))
		return utils.JSONError(c, http.StatusInternalServerError, constants.ErrLoginUser)
	}

	companyID := reqLogin.CompanyID
	role := user.Role

	if companyID != "" {
		member, verifyErr := ctrl.companyService.VerifyMembership(companyID, user.ID)
		if verifyErr != nil {
			ctrl.logger.Error("error verifying company membership", zap.Error(verifyErr),
				zap.String("user_id", user.ID), zap.String("company_id", companyID))
			return utils.JSONFail(c, http.StatusForbidden, constants.NotCompanyMember)
		}
		role = member.Role
	}

	token, err := jwt.CreateToken(ctrl.config, user.ID, companyID, role, time.Now().Add(24*time.Hour))
	if err != nil {
		ctrl.logger.Error("error while creating token", zap.Error(err))
		return utils.JSONError(c, http.StatusInternalServerError, constants.ErrLoginUser)
	}

	userCookie := &fiber.Cookie{
		Name:    constants.CookieUser,
		Value:   token,
		Expires: time.Now().Add(24 * time.Hour),
	}
	c.Cookie(userCookie)

	return utils.JSONSuccess(c, http.StatusOK, map[string]interface{}{
		"token":      token,
		"user":       user,
		"company_id": companyID,
		"role":       role,
	})
}

func (ctrl *AuthController) Register(c *fiber.Ctx) error {
	var req structs.ReqRegisterUser
	err := json.Unmarshal(c.Body(), &req)
	if err != nil {
		return utils.JSONFail(c, http.StatusBadRequest, err.Error())
	}

	validate := validator.New()
	err = validate.Struct(req)
	if err != nil {
		return utils.JSONFail(c, http.StatusBadRequest, utils.ValidatorErrorString(err))
	}

	user, err := ctrl.userService.RegisterUser(models.User{
		Name:         req.FirstName + " " + req.LastName,
		Email:        req.Email,
		PasswordHash: req.Password,
		Role:         req.Roles,
		JoiningDate:  time.Now().Format("2006-01-02"),
	})
	if err != nil {
		ctrl.logger.Error("error while register user", zap.Error(err))
		return utils.JSONError(c, http.StatusInternalServerError, constants.ErrInsertUser)
	}

	return utils.JSONSuccess(c, http.StatusCreated, user)
}

func (ctrl *AuthController) SelectCompany(c *fiber.Ctx) error {
	var req structs.ReqSelectCompany
	err := json.Unmarshal(c.Body(), &req)
	if err != nil {
		return utils.JSONFail(c, http.StatusBadRequest, err.Error())
	}

	validate := validator.New()
	err = validate.Struct(req)
	if err != nil {
		return utils.JSONFail(c, http.StatusBadRequest, utils.ValidatorErrorString(err))
	}

	employeeID := c.Locals(constants.ContextUid).(string)

	member, err := ctrl.companyService.VerifyMembership(req.CompanyID, employeeID)
	if err != nil {
		ctrl.logger.Error("error verifying company membership for selection", zap.Error(err),
			zap.String("user_id", employeeID), zap.String("company_id", req.CompanyID))
		return utils.JSONFail(c, http.StatusForbidden, constants.NotCompanyMember)
	}

	user, err := ctrl.userService.GetUser(employeeID)
	if err != nil {
		ctrl.logger.Error("error fetching user for company selection", zap.Error(err))
		return utils.JSONError(c, http.StatusInternalServerError, constants.ErrGetUser)
	}

	token, err := jwt.CreateToken(ctrl.config, user.ID, req.CompanyID, member.Role, time.Now().Add(24*time.Hour))
	if err != nil {
		ctrl.logger.Error("error while creating token for company selection", zap.Error(err))
		return utils.JSONError(c, http.StatusInternalServerError, constants.ErrLoginUser)
	}

	userCookie := &fiber.Cookie{
		Name:    constants.CookieUser,
		Value:   token,
		Expires: time.Now().Add(24 * time.Hour),
	}
	c.Cookie(userCookie)

	return utils.JSONSuccess(c, http.StatusOK, map[string]interface{}{
		"token":      token,
		"company_id": req.CompanyID,
		"role":       member.Role,
	})
}
