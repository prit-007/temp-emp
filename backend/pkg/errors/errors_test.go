package errors

import (
	"errors"
	"testing"

	"github.com/stretchr/testify/assert"
)

func TestAppError_Error(t *testing.T) {
	tests := []struct {
		name     string
		appErr   *AppError
		expected string
	}{
		{
			name:     "Error with no underlying error",
			appErr:   New(ErrNotFound, "resource not found", 404),
			expected: "[NOT_FOUND] resource not found",
		},
		{
			name:     "Error with underlying error",
			appErr:   Wrap(ErrInternal, errors.New("db connection failed"), "database error", 500),
			expected: "[INTERNAL_ERROR] database error: db connection failed",
		},
	}

	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			assert.Equal(t, tt.expected, tt.appErr.Error())
		})
	}
}

func TestAppError_Unwrap(t *testing.T) {
	underlying := errors.New("underlying error")
	appErr := Wrap(ErrInternal, underlying, "wrapped error", 500)

	assert.Equal(t, underlying, appErr.Unwrap())
	assert.True(t, errors.Is(appErr, underlying))
}

func TestNew(t *testing.T) {
	appErr := New(ErrValidation, "invalid input", 400)

	assert.Equal(t, ErrValidation, appErr.Code)
	assert.Equal(t, "invalid input", appErr.Message)
	assert.Equal(t, 400, appErr.StatusCode)
	assert.Nil(t, appErr.Err)
}

func TestWrap(t *testing.T) {
	underlying := errors.New("original error")
	appErr := Wrap(ErrInternal, underlying, "wrapped message", 500)

	assert.Equal(t, ErrInternal, appErr.Code)
	assert.Equal(t, "wrapped message", appErr.Message)
	assert.Equal(t, 500, appErr.StatusCode)
	assert.Equal(t, underlying, appErr.Err)
}

func TestWithDetails(t *testing.T) {
	appErr := New(ErrValidation, "validation failed", 400)
	result := WithDetails(appErr, "field 'email' is invalid")

	assert.Equal(t, "field 'email' is invalid", result.Details)
	assert.Equal(t, appErr, result)
}

func TestIsAppError(t *testing.T) {
	tests := []struct {
		name     string
		err      error
		expected bool
	}{
		{
			name:     "AppError returns true",
			err:      New(ErrNotFound, "not found", 404),
			expected: true,
		},
		{
			name:     "Wrapped AppError returns true",
			err:      Wrap(ErrInternal, errors.New("test"), "test", 500),
			expected: true,
		},
		{
			name:     "Regular error returns false",
			err:      errors.New("regular error"),
			expected: false,
		},
		{
			name:     "Nil returns false",
			err:      nil,
			expected: false,
		},
	}

	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			result := IsAppError(tt.err)
			assert.Equal(t, tt.expected, result)
		})
	}
}

func TestGetAppError(t *testing.T) {
	appErr := New(ErrNotFound, "not found", 404)
	result := GetAppError(appErr)

	assert.Equal(t, appErr, result)
	assert.Equal(t, ErrNotFound, result.Code)
}

func TestGetAppError_NotAppError(t *testing.T) {
	result := GetAppError(errors.New("regular error"))
	assert.Nil(t, result)
}

func TestGetAppError_Nil(t *testing.T) {
	result := GetAppError(nil)
	assert.Nil(t, result)
}

func TestInternal(t *testing.T) {
	appErr := Internal("something went wrong")

	assert.Equal(t, ErrInternal, appErr.Code)
	assert.Equal(t, "something went wrong", appErr.Message)
	assert.Equal(t, 500, appErr.StatusCode)
}

func TestInternalWrap(t *testing.T) {
	underlying := errors.New("db error")
	appErr := InternalWrap(underlying, "database operation failed")

	assert.Equal(t, ErrInternal, appErr.Code)
	assert.Equal(t, "database operation failed", appErr.Message)
	assert.Equal(t, 500, appErr.StatusCode)
	assert.Equal(t, underlying, appErr.Err)
}

func TestNotFound(t *testing.T) {
	appErr := NotFound("user not found")

	assert.Equal(t, ErrNotFound, appErr.Code)
	assert.Equal(t, "user not found", appErr.Message)
	assert.Equal(t, 404, appErr.StatusCode)
}

func TestValidation(t *testing.T) {
	appErr := Validation("email is required")

	assert.Equal(t, ErrValidation, appErr.Code)
	assert.Equal(t, "email is required", appErr.Message)
	assert.Equal(t, 400, appErr.StatusCode)
}

func TestUnauthorized(t *testing.T) {
	appErr := Unauthorized("invalid token")

	assert.Equal(t, ErrUnauthorized, appErr.Code)
	assert.Equal(t, "invalid token", appErr.Message)
	assert.Equal(t, 401, appErr.StatusCode)
}

func TestForbidden(t *testing.T) {
	appErr := Forbidden("access denied")

	assert.Equal(t, ErrForbidden, appErr.Code)
	assert.Equal(t, "access denied", appErr.Message)
	assert.Equal(t, 403, appErr.StatusCode)
}

func TestConflict(t *testing.T) {
	appErr := Conflict("resource already exists")

	assert.Equal(t, ErrConflict, appErr.Code)
	assert.Equal(t, "resource already exists", appErr.Message)
	assert.Equal(t, 409, appErr.StatusCode)
}

func TestBadRequest(t *testing.T) {
	appErr := BadRequest("invalid request body")

	assert.Equal(t, ErrBadRequest, appErr.Code)
	assert.Equal(t, "invalid request body", appErr.Message)
	assert.Equal(t, 400, appErr.StatusCode)
}

func TestServiceUnavailable(t *testing.T) {
	appErr := ServiceUnavailable("service temporarily unavailable")

	assert.Equal(t, ErrServiceUnavailable, appErr.Code)
	assert.Equal(t, "service temporarily unavailable", appErr.Message)
	assert.Equal(t, 503, appErr.StatusCode)
}

func TestCompanyNotFound(t *testing.T) {
	appErr := CompanyNotFound()

	assert.Equal(t, ErrCompanyNotFound, appErr.Code)
	assert.Equal(t, "company not found", appErr.Message)
	assert.Equal(t, 404, appErr.StatusCode)
}

func TestCompanyInactive(t *testing.T) {
	appErr := CompanyInactive()

	assert.Equal(t, ErrCompanyInactive, appErr.Code)
	assert.Equal(t, "company is inactive or suspended", appErr.Message)
	assert.Equal(t, 403, appErr.StatusCode)
}

func TestNotCompanyMember(t *testing.T) {
	appErr := NotCompanyMember()

	assert.Equal(t, ErrNotCompanyMember, appErr.Code)
	assert.Equal(t, "you are not a member of this company", appErr.Message)
	assert.Equal(t, 403, appErr.StatusCode)
}

func TestCompanySlugExists(t *testing.T) {
	appErr := CompanySlugExists()

	assert.Equal(t, ErrCompanySlugExists, appErr.Code)
	assert.Equal(t, "company slug already exists", appErr.Message)
	assert.Equal(t, 409, appErr.StatusCode)
}

func TestAlreadyCompanyMember(t *testing.T) {
	appErr := AlreadyCompanyMember()

	assert.Equal(t, ErrAlreadyMember, appErr.Code)
	assert.Equal(t, "user is already a member of this company", appErr.Message)
	assert.Equal(t, 409, appErr.StatusCode)
}

func TestErrorCodes(t *testing.T) {
	assert.Equal(t, ErrorCode("INTERNAL_ERROR"), ErrInternal)
	assert.Equal(t, ErrorCode("VALIDATION_ERROR"), ErrValidation)
	assert.Equal(t, ErrorCode("NOT_FOUND"), ErrNotFound)
	assert.Equal(t, ErrorCode("UNAUTHORIZED"), ErrUnauthorized)
	assert.Equal(t, ErrorCode("FORBIDDEN"), ErrForbidden)
	assert.Equal(t, ErrorCode("CONFLICT"), ErrConflict)
	assert.Equal(t, ErrorCode("BAD_REQUEST"), ErrBadRequest)
	assert.Equal(t, ErrorCode("TOO_MANY_REQUESTS"), ErrTooManyRequests)
	assert.Equal(t, ErrorCode("SERVICE_UNAVAILABLE"), ErrServiceUnavailable)
	assert.Equal(t, ErrorCode("COMPANY_NOT_FOUND"), ErrCompanyNotFound)
	assert.Equal(t, ErrorCode("COMPANY_INACTIVE"), ErrCompanyInactive)
	assert.Equal(t, ErrorCode("NOT_COMPANY_MEMBER"), ErrNotCompanyMember)
	assert.Equal(t, ErrorCode("COMPANY_SLUG_EXISTS"), ErrCompanySlugExists)
	assert.Equal(t, ErrorCode("ALREADY_COMPANY_MEMBER"), ErrAlreadyMember)
	assert.Equal(t, ErrorCode("USER_NOT_FOUND"), ErrUserNotFound)
	assert.Equal(t, ErrorCode("INVALID_CREDENTIALS"), ErrInvalidCredentials)
	assert.Equal(t, ErrorCode("DUPLICATE_EMAIL"), ErrDuplicateEmail)
	assert.Equal(t, ErrorCode("RECORD_NOT_FOUND"), ErrRecordNotFound)
	assert.Equal(t, ErrorCode("RECORD_CONFLICT"), ErrRecordConflict)
	assert.Equal(t, ErrorCode("SHUTDOWN_INITIATED"), ErrShutdownInitiated)
}

func TestAppErrorStruct(t *testing.T) {
	appErr := &AppError{
		Code:       ErrValidation,
		Message:    "test message",
		Details:    "test details",
		StatusCode: 400,
		Err:        errors.New("underlying"),
	}

	assert.Equal(t, ErrValidation, appErr.Code)
	assert.Equal(t, "test message", appErr.Message)
	assert.Equal(t, "test details", appErr.Details)
	assert.Equal(t, 400, appErr.StatusCode)
	assert.NotNil(t, appErr.Err)
}

func TestAppErrorWithDetails(t *testing.T) {
	appErr := New(ErrValidation, "validation error", 400)
	appErr.Details = "field 'name' is required"

	assert.Equal(t, "field 'name' is required", appErr.Details)
}

func TestErrorChaining(t *testing.T) {
	err1 := errors.New("level 1")
	err2 := Wrap(ErrInternal, err1, "level 2", 500)
	err3 := Wrap(ErrInternal, err2, "level 3", 500)

	assert.True(t, errors.Is(err3, err1))
	assert.True(t, errors.Is(err3, err2))
	assert.False(t, errors.Is(err3, errors.New("unrelated")))
}

func TestErrorTypes(t *testing.T) {
	tests := []struct {
		name   string
		err    error
		errTyp ErrorCode
	}{
		{"Internal", Internal("test"), ErrInternal},
		{"NotFound", NotFound("test"), ErrNotFound},
		{"Validation", Validation("test"), ErrValidation},
		{"Unauthorized", Unauthorized("test"), ErrUnauthorized},
		{"Forbidden", Forbidden("test"), ErrForbidden},
		{"Conflict", Conflict("test"), ErrConflict},
		{"BadRequest", BadRequest("test"), ErrBadRequest},
		{"ServiceUnavailable", ServiceUnavailable("test"), ErrServiceUnavailable},
		{"CompanyNotFound", CompanyNotFound(), ErrCompanyNotFound},
		{"CompanyInactive", CompanyInactive(), ErrCompanyInactive},
		{"NotCompanyMember", NotCompanyMember(), ErrNotCompanyMember},
		{"CompanySlugExists", CompanySlugExists(), ErrCompanySlugExists},
		{"AlreadyCompanyMember", AlreadyCompanyMember(), ErrAlreadyMember},
	}

	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			appErr := GetAppError(tt.err)
			assert.NotNil(t, appErr)
			assert.Equal(t, tt.errTyp, appErr.Code)
		})
	}
}

func TestNewVsWrap(t *testing.T) {
	newErr := New(ErrInternal, "new error", 500)
	wrapErr := Wrap(ErrInternal, errors.New("underlying"), "wrapped error", 500)

	assert.Nil(t, newErr.Err)
	assert.NotNil(t, wrapErr.Err)
	assert.Equal(t, "underlying", wrapErr.Err.Error())
}
