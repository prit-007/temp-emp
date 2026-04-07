package v1

import (
	"database/sql"
	"encoding/json"
	"errors"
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

type CompanyController struct {
	companyService *services.CompanyService
	logger         *zap.Logger
}

func NewCompanyController(goqu *goqu.Database, logger *zap.Logger) (*CompanyController, error) {
	companyModel, err := models.InitCompanyModel(goqu)
	if err != nil {
		return nil, err
	}
	userModel, err := models.InitUserModel(goqu)
	if err != nil {
		return nil, err
	}
	companySvc := services.NewCompanyService(&companyModel, &userModel)
	return &CompanyController{
		companyService: companySvc,
		logger:         logger,
	}, nil
}

func (ctrl *CompanyController) CreateCompany(c *fiber.Ctx) error {
	var req structs.ReqCreateCompany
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

	user, err := ctrl.companyService.GetUserModel().GetById(employeeID)
	if err != nil {
		if errors.Is(err, sql.ErrNoRows) {
			return utils.JSONFail(c, http.StatusNotFound, constants.UserNotExist)
		}
		ctrl.logger.Error("error fetching user for company creation", zap.Error(err))
		return utils.JSONError(c, http.StatusInternalServerError, constants.ErrGetUser)
	}

	company, err := ctrl.companyService.CreateCompany(req.Name, req.Slug, req.Description, user.Email)
	if err != nil {
		ctrl.logger.Error("error creating company", zap.Error(err), zap.String("slug", req.Slug))
		if err.Error() == "[COMPANY_SLUG_EXISTS] company slug already exists" {
			return utils.JSONFail(c, http.StatusConflict, constants.CompanySlugExists)
		}
		return utils.JSONError(c, http.StatusInternalServerError, "error creating company")
	}

	return utils.JSONSuccess(c, http.StatusCreated, company)
}

func (ctrl *CompanyController) GetMyCompanies(c *fiber.Ctx) error {
	employeeID := c.Locals(constants.ContextUid).(string)

	companies, err := ctrl.companyService.GetCompaniesForEmployee(employeeID)
	if err != nil {
		ctrl.logger.Error("error fetching companies for employee", zap.Error(err), zap.String("employee_id", employeeID))
		return utils.JSONError(c, http.StatusInternalServerError, "error fetching companies")
	}

	return utils.JSONSuccess(c, http.StatusOK, companies)
}

func (ctrl *CompanyController) GetCompany(c *fiber.Ctx) error {
	companyID := c.Params(constants.ParamCompanyId)

	company, err := ctrl.companyService.GetCompanyByID(companyID)
	if err != nil {
		ctrl.logger.Error("error fetching company", zap.Error(err), zap.String("company_id", companyID))
		return utils.JSONError(c, http.StatusInternalServerError, "error fetching company")
	}

	return utils.JSONSuccess(c, http.StatusOK, company)
}

func (ctrl *CompanyController) GetCompanyBySlug(c *fiber.Ctx) error {
	slug := c.Params("slug")

	company, err := ctrl.companyService.GetCompanyBySlug(slug)
	if err != nil {
		ctrl.logger.Error("error fetching company by slug", zap.Error(err), zap.String("slug", slug))
		return utils.JSONError(c, http.StatusInternalServerError, "error fetching company")
	}

	return utils.JSONSuccess(c, http.StatusOK, company)
}

func (ctrl *CompanyController) AddMember(c *fiber.Ctx) error {
	companyID := c.Params(constants.ParamCompanyId)

	var req structs.ReqAddCompanyMember
	err := json.Unmarshal(c.Body(), &req)
	if err != nil {
		return utils.JSONFail(c, http.StatusBadRequest, err.Error())
	}

	validate := validator.New()
	err = validate.Struct(req)
	if err != nil {
		return utils.JSONFail(c, http.StatusBadRequest, utils.ValidatorErrorString(err))
	}

	err = ctrl.companyService.AddMemberToCompany(companyID, req.EmployeeID, req.Role)
	if err != nil {
		ctrl.logger.Error("error adding member to company", zap.Error(err), zap.String("company_id", companyID))
		if err.Error() == "[ALREADY_COMPANY_MEMBER] user is already a member of this company" {
			return utils.JSONFail(c, http.StatusConflict, "user is already a member of this company")
		}
		return utils.JSONError(c, http.StatusInternalServerError, "error adding member")
	}

	return utils.JSONSuccess(c, http.StatusOK, fiber.Map{
		"message": "member added successfully",
	})
}

func (ctrl *CompanyController) RemoveMember(c *fiber.Ctx) error {
	companyID := c.Params(constants.ParamCompanyId)
	employeeID := c.Params(constants.ParamEmployeeId)

	err := ctrl.companyService.RemoveMemberFromCompany(companyID, employeeID)
	if err != nil {
		ctrl.logger.Error("error removing member from company", zap.Error(err),
			zap.String("company_id", companyID), zap.String("employee_id", employeeID))
		return utils.JSONError(c, http.StatusInternalServerError, "error removing member")
	}

	return utils.JSONSuccess(c, http.StatusOK, fiber.Map{
		"message": "member removed successfully",
	})
}

func (ctrl *CompanyController) GetMembers(c *fiber.Ctx) error {
	companyID := c.Params(constants.ParamCompanyId)

	members, err := ctrl.companyService.GetMembersByCompany(companyID)
	if err != nil {
		ctrl.logger.Error("error fetching company members", zap.Error(err), zap.String("company_id", companyID))
		return utils.JSONError(c, http.StatusInternalServerError, "error fetching members")
	}

	return utils.JSONSuccess(c, http.StatusOK, members)
}
