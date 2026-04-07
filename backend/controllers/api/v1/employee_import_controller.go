package v1

import (
	"net/http"
	"strings"

	"github.com/doug-martin/goqu/v9"
	"github.com/gofiber/fiber/v2"
	"go.uber.org/zap"

	"github.com/employeepro/backend/constants"
	"github.com/employeepro/backend/models"
	"github.com/employeepro/backend/services"
	"github.com/employeepro/backend/utils"
)

type EmployeeImportController struct {
	importService *services.EmployeeImportService
	logger        *zap.Logger
}

func NewEmployeeImportController(goqu *goqu.Database, logger *zap.Logger) (*EmployeeImportController, error) {
	userModel, err := models.InitUserModel(goqu)
	if err != nil {
		return nil, err
	}
	companyModel, err := models.InitCompanyModel(goqu)
	if err != nil {
		return nil, err
	}
	importSvc := services.NewEmployeeImportService(&userModel, &companyModel)
	return &EmployeeImportController{
		importService: importSvc,
		logger:        logger,
	}, nil
}

func (ctrl *EmployeeImportController) GetTemplate(c *fiber.Ctx) error {
	template := ctrl.importService.GetImportTemplate()
	return utils.JSONSuccess(c, http.StatusOK, template)
}

func (ctrl *EmployeeImportController) PreviewImport(c *fiber.Ctx) error {
	file, err := c.FormFile("file")
	if err != nil {
		return utils.JSONFail(c, http.StatusBadRequest, "file is required")
	}

	f, err := file.Open()
	if err != nil {
		return utils.JSONError(c, http.StatusInternalServerError, "error opening file")
	}
	defer func() { _ = f.Close() }()

	fileHeader := make([]byte, 512)
	_, err = f.Read(fileHeader)
	if err != nil {
		return utils.JSONError(c, http.StatusInternalServerError, "error reading file")
	}
	_, _ = f.Seek(0, 0)

	fileData := make([]byte, file.Size)
	_, err = f.Read(fileData)
	if err != nil {
		return utils.JSONError(c, http.StatusInternalServerError, "error reading file data")
	}

	fileName := strings.ToLower(file.Filename)
	var records []models.EmployeeImportRecord

	switch {
	case strings.HasSuffix(fileName, ".csv"):
		records, err = ctrl.importService.ParseCSV(fileData, "")
	case strings.HasSuffix(fileName, ".xlsx"), strings.HasSuffix(fileName, ".xls"):
		records, err = ctrl.importService.ParseExcel(fileData, "")
	default:
		return utils.JSONFail(c, http.StatusBadRequest, "unsupported file type. use .csv, .xlsx, or .xls")
	}

	if err != nil {
		return utils.JSONFail(c, http.StatusBadRequest, err.Error())
	}

	if len(records) > 1000 {
		return utils.JSONFail(c, http.StatusBadRequest, "maximum 1000 rows allowed per import")
	}

	records = ctrl.importService.ValidateRecords(records, "")

	return utils.JSONSuccess(c, http.StatusOK, fiber.Map{
		"total_rows":   len(records),
		"valid_rows":   countByStatus(records, "pending"),
		"invalid_rows": countByStatus(records, "failed"),
		"records":      records,
	})
}

func (ctrl *EmployeeImportController) ExecuteImport(c *fiber.Ctx) error {
	file, err := c.FormFile("file")
	if err != nil {
		return utils.JSONFail(c, http.StatusBadRequest, "file is required")
	}

	f, err := file.Open()
	if err != nil {
		return utils.JSONError(c, http.StatusInternalServerError, "error opening file")
	}
	defer func() { _ = f.Close() }()

	fileData := make([]byte, file.Size)
	_, err = f.Read(fileData)
	if err != nil {
		return utils.JSONError(c, http.StatusInternalServerError, "error reading file data")
	}

	fileName := strings.ToLower(file.Filename)
	var records []models.EmployeeImportRecord

	switch {
	case strings.HasSuffix(fileName, ".csv"):
		records, err = ctrl.importService.ParseCSV(fileData, "")
	case strings.HasSuffix(fileName, ".xlsx"), strings.HasSuffix(fileName, ".xls"):
		records, err = ctrl.importService.ParseExcel(fileData, "")
	default:
		return utils.JSONFail(c, http.StatusBadRequest, "unsupported file type. use .csv, .xlsx, or .xls")
	}

	if err != nil {
		return utils.JSONFail(c, http.StatusBadRequest, err.Error())
	}

	if len(records) > 1000 {
		return utils.JSONFail(c, http.StatusBadRequest, "maximum 1000 rows allowed per import")
	}

	records = ctrl.importService.ValidateRecords(records, "")

	companyID := c.Locals(constants.ContextCompanyId).(string)
	importedBy := c.Locals(constants.ContextUid).(string)

	result, err := ctrl.importService.BulkImport(records, companyID, importedBy)
	if err != nil {
		ctrl.logger.Error("error during bulk import", zap.Error(err))
		return utils.JSONError(c, http.StatusInternalServerError, "error during bulk import")
	}

	return utils.JSONSuccess(c, http.StatusOK, result)
}

func countByStatus(records []models.EmployeeImportRecord, status string) int {
	count := 0
	for i := range records {
		if records[i].Status == status {
			count++
		}
	}
	return count
}
