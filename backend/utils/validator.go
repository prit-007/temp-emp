package utils

import (
	"errors"
	"strings"

	"gopkg.in/go-playground/validator.v9"
)

func ValidatorErrorString(err error) string {
	var errMsgs []string
	var errs validator.ValidationErrors
	if errors.As(err, &errs) {
		for _, e := range errs {
			errMsgs = append(errMsgs, e.Field()+" is "+e.Tag())
		}
	}
	return strings.Join(errMsgs, ", ")
}
