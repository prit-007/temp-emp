package utils

import (
	"strings"

	"gopkg.in/go-playground/validator.v9"
)

func ValidatorErrorString(err error) string {
	var errMsgs []string
	if errs, ok := err.(validator.ValidationErrors); ok {
		for _, e := range errs {
			errMsgs = append(errMsgs, e.Field()+" is "+e.Tag())
		}
	}
	return strings.Join(errMsgs, ", ")
}
