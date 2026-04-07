package services

import (
	"bytes"
	"crypto/rand"
	"encoding/csv"
	"fmt"
	"math/big"
	"strings"
	"time"

	"github.com/xuri/excelize/v2"

	"github.com/employeepro/backend/models"
	apperr "github.com/employeepro/backend/pkg/errors"
	"github.com/employeepro/backend/utils"
)

type EmployeeImportService struct {
	userModel    *models.UserModel
	companyModel *models.CompanyModel
}

func NewEmployeeImportService(userModel *models.UserModel, companyModel *models.CompanyModel) *EmployeeImportService {
	return &EmployeeImportService{
		userModel:    userModel,
		companyModel: companyModel,
	}
}

func (svc *EmployeeImportService) GetImportTemplate() models.EmployeeImportTemplate {
	return models.EmployeeImportTemplate{
		Columns: []string{
			"name", "email", "phone", "department", "role", "joining_date", "manager_email",
		},
		Sample: []map[string]string{
			{
				"name":          "John Doe",
				"email":         "john@example.com",
				"phone":         "+1234567890",
				"department":    "Engineering",
				"role":          "employee",
				"joining_date":  "2024-01-15",
				"manager_email": "manager@example.com",
			},
		},
	}
}

func (svc *EmployeeImportService) ParseCSV(data []byte, companyID string) ([]models.EmployeeImportRecord, error) {
	reader := csv.NewReader(bytes.NewReader(data))
	records, err := reader.ReadAll()
	if err != nil {
		return nil, apperr.BadRequest("invalid CSV format")
	}

	if len(records) < 2 {
		return nil, apperr.BadRequest("CSV must contain header row and at least one data row")
	}

	header := records[0]
	columnMap := make(map[string]int)
	for i, col := range header {
		columnMap[strings.ToLower(strings.TrimSpace(col))] = i
	}

	requiredCols := []string{"name", "email"}
	for _, col := range requiredCols {
		if _, ok := columnMap[col]; !ok {
			return nil, apperr.BadRequest(fmt.Sprintf("missing required column: %s", col))
		}
	}

	var importRecords []models.EmployeeImportRecord
	for i, row := range records[1:] {
		record := models.EmployeeImportRecord{
			RowNumber: i + 2,
		}

		if idx, ok := columnMap["name"]; ok && idx < len(row) {
			record.Name = strings.TrimSpace(row[idx])
		}
		if idx, ok := columnMap["email"]; ok && idx < len(row) {
			record.Email = strings.TrimSpace(row[idx])
		}
		if idx, ok := columnMap["phone"]; ok && idx < len(row) {
			record.Phone = strings.TrimSpace(row[idx])
		}
		if idx, ok := columnMap["department"]; ok && idx < len(row) {
			record.Department = strings.TrimSpace(row[idx])
		}
		if idx, ok := columnMap["role"]; ok && idx < len(row) {
			record.Role = strings.TrimSpace(row[idx])
		}
		if idx, ok := columnMap["joining_date"]; ok && idx < len(row) {
			record.JoiningDate = strings.TrimSpace(row[idx])
		}
		if idx, ok := columnMap["manager_email"]; ok && idx < len(row) {
			record.ManagerEmail = strings.TrimSpace(row[idx])
		}

		importRecords = append(importRecords, record)
	}

	return importRecords, nil
}

func (svc *EmployeeImportService) ParseExcel(data []byte, companyID string) ([]models.EmployeeImportRecord, error) {
	f, err := excelize.OpenReader(bytes.NewReader(data))
	if err != nil {
		return nil, apperr.BadRequest("invalid Excel file format")
	}
	defer func() { _ = f.Close() }()

	sheetName := f.GetSheetName(0)
	if sheetName == "" {
		return nil, apperr.BadRequest("Excel file must contain at least one sheet")
	}

	rows, err := f.GetRows(sheetName)
	if err != nil {
		return nil, apperr.BadRequest("error reading Excel file")
	}

	if len(rows) < 2 {
		return nil, apperr.BadRequest("Excel must contain header row and at least one data row")
	}

	header := rows[0]
	columnMap := make(map[string]int)
	for i, col := range header {
		columnMap[strings.ToLower(strings.TrimSpace(col))] = i
	}

	requiredCols := []string{"name", "email"}
	for _, col := range requiredCols {
		if _, ok := columnMap[col]; !ok {
			return nil, apperr.BadRequest(fmt.Sprintf("missing required column: %s", col))
		}
	}

	var importRecords []models.EmployeeImportRecord
	for i, row := range rows[1:] {
		record := models.EmployeeImportRecord{
			RowNumber: i + 2,
		}

		if idx, ok := columnMap["name"]; ok && idx < len(row) {
			record.Name = strings.TrimSpace(row[idx])
		}
		if idx, ok := columnMap["email"]; ok && idx < len(row) {
			record.Email = strings.TrimSpace(row[idx])
		}
		if idx, ok := columnMap["phone"]; ok && idx < len(row) {
			record.Phone = strings.TrimSpace(row[idx])
		}
		if idx, ok := columnMap["department"]; ok && idx < len(row) {
			record.Department = strings.TrimSpace(row[idx])
		}
		if idx, ok := columnMap["role"]; ok && idx < len(row) {
			record.Role = strings.TrimSpace(row[idx])
		}
		if idx, ok := columnMap["joining_date"]; ok && idx < len(row) {
			record.JoiningDate = strings.TrimSpace(row[idx])
		}
		if idx, ok := columnMap["manager_email"]; ok && idx < len(row) {
			record.ManagerEmail = strings.TrimSpace(row[idx])
		}

		importRecords = append(importRecords, record)
	}

	return importRecords, nil
}

func (svc *EmployeeImportService) ValidateRecords(records []models.EmployeeImportRecord, companyID string) []models.EmployeeImportRecord {
	for i := range records {
		if records[i].Name == "" {
			records[i].Status = "failed"
			records[i].ErrorMessage = "name is required"
			continue
		}

		if records[i].Email == "" {
			records[i].Status = "failed"
			records[i].ErrorMessage = "email is required"
			continue
		}

		if !isValidEmail(records[i].Email) {
			records[i].Status = "failed"
			records[i].ErrorMessage = "invalid email format"
			continue
		}

		_, err := svc.userModel.GetByEmail(records[i].Email)
		if err == nil {
			records[i].Status = "failed"
			records[i].ErrorMessage = "email already exists"
			continue
		}

		if records[i].Role == "" {
			records[i].Role = "employee"
		}

		validRoles := map[string]bool{
			"owner":        true,
			"admin":        true,
			"manager":      true,
			"employee":     true,
			"project_lead": true,
		}
		if !validRoles[records[i].Role] {
			records[i].Status = "failed"
			records[i].ErrorMessage = "invalid role. must be one of: owner, admin, manager, employee, project_lead"
			continue
		}

		if records[i].JoiningDate != "" {
			_, err := time.Parse("2006-01-02", records[i].JoiningDate)
			if err != nil {
				records[i].Status = "failed"
				records[i].ErrorMessage = "invalid joining_date format. use YYYY-MM-DD"
				continue
			}
		}

		records[i].Status = "pending"
	}

	return records
}

func (svc *EmployeeImportService) BulkImport(records []models.EmployeeImportRecord, companyID, importedBy string) (*models.BulkImportResult, error) {
	result := &models.BulkImportResult{
		TotalRows:  len(records),
		ImportedAt: time.Now(),
		ImportedBy: importedBy,
		CompanyID:  companyID,
	}

	emailToID := make(map[string]string)

	for i := range records {
		if records[i].Status == "failed" {
			result.FailureCount++
			continue
		}

		password := generateSecurePassword()
		hashedPassword, err := utils.HashPassword(password)
		if err != nil {
			records[i].Status = "failed"
			records[i].ErrorMessage = "error processing password"
			result.FailureCount++
			continue
		}

		joiningDate := time.Now().Format("2006-01-02")
		if records[i].JoiningDate != "" {
			joiningDate = records[i].JoiningDate
		}

		phone := records[i].Phone
		var phonePtr *string
		if phone != "" {
			phonePtr = &phone
		}
		user := models.User{
			Name:         records[i].Name,
			Email:        records[i].Email,
			Phone:        phonePtr,
			PasswordHash: hashedPassword,
			Role:         records[i].Role,
			JoiningDate:  joiningDate,
			Status:       "active",
		}

		createdUser, err := svc.userModel.InsertUser(user)
		if err != nil {
			records[i].Status = "failed"
			records[i].ErrorMessage = fmt.Sprintf("database error: %v", err)
			result.FailureCount++
			continue
		}

		records[i].EmployeeID = createdUser.ID
		records[i].Status = "success"
		emailToID[records[i].Email] = createdUser.ID
		result.SuccessCount++

		err = svc.companyModel.AddMember(models.CompanyMember{
			CompanyID:  companyID,
			EmployeeID: createdUser.ID,
			Role:       records[i].Role,
		})
		if err != nil {
			records[i].ErrorMessage = fmt.Sprintf("employee created but failed to add to company: %v", err)
		}
	}

	result.Records = records
	return result, nil
}

func generateSecurePassword() string {
	const charset = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789!@#$%^&*"
	password := make([]byte, 12)
	for i := range password {
		n, _ := rand.Int(rand.Reader, big.NewInt(int64(len(charset))))
		password[i] = charset[n.Int64()]
	}
	return string(password)
}

func isValidEmail(email string) bool {
	parts := strings.Split(email, "@")
	if len(parts) != 2 {
		return false
	}
	if parts[0] == "" || parts[1] == "" {
		return false
	}
	if !strings.Contains(parts[1], ".") {
		return false
	}
	return true
}
