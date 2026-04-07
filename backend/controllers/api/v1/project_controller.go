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
	"github.com/employeepro/backend/utils"
)

type ProjectController struct {
	db     *goqu.Database
	logger *zap.Logger
}

func NewProjectController(goqu *goqu.Database, logger *zap.Logger) (*ProjectController, error) {
	return &ProjectController{db: goqu, logger: logger}, nil
}

func (ctrl *ProjectController) GetProjects(c *fiber.Ctx) error {
	companyID := c.Locals(constants.ContextCompanyId).(string)

	projectModel, _ := models.InitProjectModel(ctrl.db)
	projects, err := projectModel.GetProjectsByCompany(companyID)
	if err != nil {
		ctrl.logger.Error("get projects failed", zap.Error(err))
		return utils.JSONError(c, http.StatusInternalServerError, err.Error())
	}

	return utils.JSONSuccess(c, http.StatusOK, projects)
}

func (ctrl *ProjectController) CreateProject(c *fiber.Ctx) error {
	var req struct {
		Name        string  `json:"name" validate:"required"`
		Description string  `json:"description"`
		StartDate   string  `json:"start_date"`
		EndDate     string  `json:"end_date"`
		Budget      float64 `json:"budget"`
	}

	if err := c.BodyParser(&req); err != nil {
		return utils.JSONFail(c, http.StatusBadRequest, "invalid request")
	}

	validate := validator.New()
	if err := validate.Struct(req); err != nil {
		return utils.JSONFail(c, http.StatusBadRequest, utils.ValidatorErrorString(err))
	}

	projectModel, _ := models.InitProjectModel(ctrl.db)

	project := models.Project{
		CompanyID:   c.Locals(constants.ContextCompanyId).(string),
		Name:        req.Name,
		Description: req.Description,
		Budget:      req.Budget,
		CreatedBy:   c.Locals(constants.ContextUid).(string),
	}

	if req.StartDate != "" {
		sd, _ := time.Parse("2006-01-02", req.StartDate)
		project.StartDate = &sd
	}
	if req.EndDate != "" {
		ed, _ := time.Parse("2006-01-02", req.EndDate)
		project.EndDate = &ed
	}

	result, err := projectModel.CreateProject(project)
	if err != nil {
		ctrl.logger.Error("create project failed", zap.Error(err))
		return utils.JSONError(c, http.StatusInternalServerError, err.Error())
	}

	return utils.JSONSuccess(c, http.StatusCreated, result)
}

func (ctrl *ProjectController) UpdateProject(c *fiber.Ctx) error {
	projectID := c.Params("id")
	companyID := c.Locals(constants.ContextCompanyId).(string)

	var req map[string]interface{}
	if err := c.BodyParser(&req); err != nil {
		return utils.JSONFail(c, http.StatusBadRequest, "invalid request")
	}

	delete(req, "id")
	delete(req, "company_id")
	delete(req, "created_at")

	projectModel, _ := models.InitProjectModel(ctrl.db)
	err := projectModel.UpdateProject(projectID, req, companyID)
	if err != nil {
		ctrl.logger.Error("update project failed", zap.Error(err))
		return utils.JSONError(c, http.StatusInternalServerError, err.Error())
	}

	return utils.JSONSuccess(c, http.StatusOK, map[string]string{"status": "updated"})
}

func (ctrl *ProjectController) DeleteProject(c *fiber.Ctx) error {
	projectID := c.Params("id")
	companyID := c.Locals(constants.ContextCompanyId).(string)

	projectModel, _ := models.InitProjectModel(ctrl.db)
	err := projectModel.DeleteProject(projectID, companyID)
	if err != nil {
		ctrl.logger.Error("delete project failed", zap.Error(err))
		return utils.JSONError(c, http.StatusInternalServerError, err.Error())
	}

	return utils.JSONSuccess(c, http.StatusOK, map[string]string{"status": "deleted"})
}

func (ctrl *ProjectController) AddMember(c *fiber.Ctx) error {
	projectID := c.Params("id")

	var req struct {
		EmployeeID string `json:"employee_id" validate:"required"`
		Role       string `json:"role"`
	}

	if err := c.BodyParser(&req); err != nil {
		return utils.JSONFail(c, http.StatusBadRequest, "invalid request")
	}

	validate := validator.New()
	if err := validate.Struct(req); err != nil {
		return utils.JSONFail(c, http.StatusBadRequest, utils.ValidatorErrorString(err))
	}

	if req.Role == "" {
		req.Role = "member"
	}

	projectModel, _ := models.InitProjectModel(ctrl.db)
	err := projectModel.AddMember(models.ProjectMember{
		ProjectID:  projectID,
		EmployeeID: req.EmployeeID,
		Role:       req.Role,
	})
	if err != nil {
		ctrl.logger.Error("add project member failed", zap.Error(err))
		return utils.JSONError(c, http.StatusInternalServerError, err.Error())
	}

	return utils.JSONSuccess(c, http.StatusOK, map[string]string{"status": "member added"})
}

func (ctrl *ProjectController) GetMembers(c *fiber.Ctx) error {
	projectID := c.Params("id")

	projectModel, _ := models.InitProjectModel(ctrl.db)
	members, err := projectModel.GetMembersByProject(projectID)
	if err != nil {
		ctrl.logger.Error("get project members failed", zap.Error(err))
		return utils.JSONError(c, http.StatusInternalServerError, err.Error())
	}

	return utils.JSONSuccess(c, http.StatusOK, members)
}

func (ctrl *ProjectController) RemoveMember(c *fiber.Ctx) error {
	projectID := c.Params("id")
	employeeID := c.Params("employeeId")

	projectModel, _ := models.InitProjectModel(ctrl.db)
	err := projectModel.RemoveMember(projectID, employeeID)
	if err != nil {
		ctrl.logger.Error("remove project member failed", zap.Error(err))
		return utils.JSONError(c, http.StatusInternalServerError, err.Error())
	}

	return utils.JSONSuccess(c, http.StatusOK, map[string]string{"status": "member removed"})
}
