package jwt

import (
	"time"

	"github.com/lestrrat-go/jwx/v2/jwa"
	"github.com/lestrrat-go/jwx/v2/jwt"

	"github.com/employeepro/backend/config"
)

func CreateToken(cfg config.AppConfig, subject, companyID, role string, expiration time.Time) (string, error) {
	token, err := jwt.NewBuilder().
		Issuer("employeepro").
		Subject(subject).
		Claim("company_id", companyID).
		Claim("role", role).
		IssuedAt(time.Now()).
		Expiration(expiration).
		Build()
	if err != nil {
		return "", err
	}

	signed, err := jwt.Sign(token, jwt.WithKey(jwa.HS256, []byte(cfg.Secret)))
	if err != nil {
		return "", err
	}
	return string(signed), nil
}

func ParseToken(cfg config.AppConfig, tokenString string) (jwt.Token, error) {
	token, err := jwt.Parse([]byte(tokenString), jwt.WithKey(jwa.HS256, []byte(cfg.Secret)))
	if err != nil {
		return nil, err
	}
	return token, nil
}
