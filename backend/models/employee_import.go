package models

import (
	"time"
)

type EmployeeImportRecord struct {
	RowNumber    int    `json:"row_number"`
	Name         string `json:"name"`
	Email        string `json:"email"`
	Phone        string `json:"phone"`
	Department   string `json:"department"`
	Role         string `json:"role"`
	JoiningDate  string `json:"joining_date"`
	ManagerEmail string `json:"manager_email"`
	Status       string `json:"status"`
	ErrorMessage string `json:"error_message,omitempty"`
	EmployeeID   string `json:"employee_id,omitempty"`
}

type BulkImportResult struct {
	TotalRows    int                    `json:"total_rows"`
	SuccessCount int                    `json:"success_count"`
	FailureCount int                    `json:"failure_count"`
	Records      []EmployeeImportRecord `json:"records"`
	ImportedAt   time.Time              `json:"imported_at"`
	ImportedBy   string                 `json:"imported_by"`
	CompanyID    string                 `json:"company_id"`
}

type EmployeeImportTemplate struct {
	Columns []string            `json:"columns"`
	Sample  []map[string]string `json:"sample"`
}
