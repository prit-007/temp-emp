package errors

import (
	"errors"
	"fmt"
	"net/http"
)

type ErrorCode string

const (
	ErrInternal           ErrorCode = "INTERNAL_ERROR"
	ErrValidation         ErrorCode = "VALIDATION_ERROR"
	ErrNotFound           ErrorCode = "NOT_FOUND"
	ErrUnauthorized       ErrorCode = "UNAUTHORIZED"
	ErrForbidden          ErrorCode = "FORBIDDEN"
	ErrConflict           ErrorCode = "CONFLICT"
	ErrBadRequest         ErrorCode = "BAD_REQUEST"
	ErrTooManyRequests    ErrorCode = "TOO_MANY_REQUESTS"
	ErrServiceUnavailable ErrorCode = "SERVICE_UNAVAILABLE"

	ErrCompanyNotFound   ErrorCode = "COMPANY_NOT_FOUND"
	ErrCompanyInactive   ErrorCode = "COMPANY_INACTIVE"
	ErrNotCompanyMember  ErrorCode = "NOT_COMPANY_MEMBER"
	ErrCompanySlugExists ErrorCode = "COMPANY_SLUG_EXISTS"
	ErrAlreadyMember     ErrorCode = "ALREADY_COMPANY_MEMBER"

	ErrUserNotFound       ErrorCode = "USER_NOT_FOUND"
	ErrInvalidCredentials ErrorCode = "INVALID_CREDENTIALS" //nolint:gosec // G101: false positive - this is an error code, not a credential
	ErrDuplicateEmail     ErrorCode = "DUPLICATE_EMAIL"

	ErrRecordNotFound ErrorCode = "RECORD_NOT_FOUND"
	ErrRecordConflict ErrorCode = "RECORD_CONFLICT"

	ErrShutdownInitiated ErrorCode = "SHUTDOWN_INITIATED"
)

type AppError struct {
	Code       ErrorCode `json:"code"`
	Message    string    `json:"message"`
	Details    string    `json:"details,omitempty"`
	StatusCode int       `json:"-"`
	Err        error     `json:"-"`
}

func (e *AppError) Error() string {
	if e.Err != nil {
		return fmt.Sprintf("[%s] %s: %v", e.Code, e.Message, e.Err)
	}
	return fmt.Sprintf("[%s] %s", e.Code, e.Message)
}

func (e *AppError) Unwrap() error {
	return e.Err
}

func New(code ErrorCode, message string, statusCode int) *AppError {
	return &AppError{
		Code:       code,
		Message:    message,
		StatusCode: statusCode,
	}
}

func Wrap(code ErrorCode, err error, message string, statusCode int) *AppError {
	return &AppError{
		Code:       code,
		Message:    message,
		StatusCode: statusCode,
		Err:        err,
	}
}

func WithDetails(e *AppError, details string) *AppError {
	e.Details = details
	return e
}

func IsAppError(err error) bool {
	var appErr *AppError
	return errors.As(err, &appErr)
}

func GetAppError(err error) *AppError {
	var appErr *AppError
	if errors.As(err, &appErr) {
		return appErr
	}
	return nil
}

func Internal(message string) *AppError {
	return New(ErrInternal, message, http.StatusInternalServerError)
}

func InternalWrap(err error, message string) *AppError {
	return Wrap(ErrInternal, err, message, http.StatusInternalServerError)
}

func NotFound(message string) *AppError {
	return New(ErrNotFound, message, http.StatusNotFound)
}

func Validation(message string) *AppError {
	return New(ErrValidation, message, http.StatusBadRequest)
}

func Unauthorized(message string) *AppError {
	return New(ErrUnauthorized, message, http.StatusUnauthorized)
}

func Forbidden(message string) *AppError {
	return New(ErrForbidden, message, http.StatusForbidden)
}

func Conflict(message string) *AppError {
	return New(ErrConflict, message, http.StatusConflict)
}

func BadRequest(message string) *AppError {
	return New(ErrBadRequest, message, http.StatusBadRequest)
}

func ServiceUnavailable(message string) *AppError {
	return New(ErrServiceUnavailable, message, http.StatusServiceUnavailable)
}

func CompanyNotFound() *AppError {
	return New(ErrCompanyNotFound, "company not found", http.StatusNotFound)
}

func CompanyInactive() *AppError {
	return New(ErrCompanyInactive, "company is inactive or suspended", http.StatusForbidden)
}

func NotCompanyMember() *AppError {
	return New(ErrNotCompanyMember, "you are not a member of this company", http.StatusForbidden)
}

func CompanySlugExists() *AppError {
	return New(ErrCompanySlugExists, "company slug already exists", http.StatusConflict)
}

func AlreadyCompanyMember() *AppError {
	return New(ErrAlreadyMember, "user is already a member of this company", http.StatusConflict)
}
