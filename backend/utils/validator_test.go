package utils

import (
	"testing"

	"github.com/stretchr/testify/assert"
	"gopkg.in/go-playground/validator.v9"
)

func TestValidatorErrorStringNil(t *testing.T) {
	result := ValidatorErrorString(nil)
	assert.Empty(t, result)
}

func TestValidatorErrorStringSingleField(t *testing.T) {
	type TestStruct struct {
		Email string `validate:"required"`
	}

	v := validator.New()
	err := v.Struct(TestStruct{Email: ""})
	assert.Error(t, err)

	result := ValidatorErrorString(err)
	assert.Contains(t, result, "Email")
	assert.Contains(t, result, "required")
}

func TestValidatorErrorStringMultipleFields(t *testing.T) {
	type TestStruct struct {
		Name  string `validate:"required"`
		Email string `validate:"required"`
	}

	v := validator.New()
	err := v.Struct(TestStruct{})
	assert.Error(t, err)

	result := ValidatorErrorString(err)
	assert.Contains(t, result, "Name")
	assert.Contains(t, result, "Email")
}
