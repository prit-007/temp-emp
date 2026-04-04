package structs

type ReqLoginUser struct {
	Email     string `json:"email" validate:"required"`
	Password  string `json:"password" validate:"required"`
	CompanyID string `json:"company_id,omitempty"`
}

type ReqRegisterUser struct {
	FirstName string `json:"first_name" validate:"required"`
	LastName  string `json:"last_name" validate:"required"`
	Email     string `json:"email" validate:"required"`
	Password  string `json:"password" validate:"required"`
	Roles     string `json:"roles" validate:"required"`
}

type ReqPunchIn struct {
	EmployeeID     string `json:"employee_id" validate:"required"`
	IdempotencyKey string `json:"idempotency_key"`
}

type ReqPunchOut struct {
	EmployeeID     string `json:"employee_id" validate:"required"`
	IdempotencyKey string `json:"idempotency_key"`
}

type ReqCreateCompany struct {
	Name        string `json:"name" validate:"required"`
	Slug        string `json:"slug" validate:"required"`
	Description string `json:"description,omitempty"`
}

type ReqAddCompanyMember struct {
	EmployeeID string `json:"employee_id" validate:"required"`
	Role       string `json:"role" validate:"required"`
}

type ReqSelectCompany struct {
	CompanyID string `json:"company_id" validate:"required"`
}

type ReqPasswordReset struct {
	Email string `json:"email" validate:"required,email"`
}

type ReqResetPassword struct {
	Token       string `json:"token" validate:"required"`
	NewPassword string `json:"new_password" validate:"required,min=8"`
}

type ReqCreateLeaveType struct {
	Name        string  `json:"name" validate:"required"`
	AnnualLimit float64 `json:"annual_limit" validate:"required,gt=0"`
	Description string  `json:"description,omitempty"`
}

type ReqUpdateLeaveType struct {
	Name        string   `json:"name"`
	AnnualLimit *float64 `json:"annual_limit"`
	Description *string  `json:"description"`
}
