package middlewares

import (
	"errors"
	"net/http"

	"github.com/gofiber/fiber/v2"
	j "github.com/lestrrat-go/jwx/v2/jwt"
	"go.uber.org/zap"

	"github.com/employeepro/backend/constants"
	"github.com/employeepro/backend/pkg/jwt"
	"github.com/employeepro/backend/utils"
)

func (m *Middleware) Authenticated(c *fiber.Ctx) error {
	token := c.Cookies(constants.CookieUser, "")
	if token == "" {
		token = c.Get("Authorization", "")
		if len(token) > 7 && token[:7] == "Bearer " {
			token = token[7:]
		} else {
			token = ""
		}
	}
	if token == "" {
		return utils.JSONFail(c, http.StatusUnauthorized, constants.Unauthenticated)
	}

	claims, err := jwt.ParseToken(m.config, token)
	if err != nil {
		if errors.Is(err, j.ErrInvalidJWT()) || errors.Is(err, j.ErrTokenExpired()) {
			return utils.JSONFail(c, http.StatusUnauthorized, constants.Unauthenticated)
		}
		m.logger.Error("error while checking user identity", zap.Error(err))
		return utils.JSONError(c, http.StatusInternalServerError, constants.ErrUnauthenticated)
	}

	c.Locals(constants.ContextUid, claims.Subject())

	companyID, ok := claims.Get("company_id")
	if ok && companyID != nil {
		c.Locals(constants.ContextCompanyId, companyID)
	}

	role, ok := claims.Get("role")
	if ok && role != nil {
		c.Locals(constants.ContextRole, role)
	}

	return c.Next()
}

func (m *Middleware) RequireCompany(c *fiber.Ctx) error {
	companyID := c.Locals(constants.ContextCompanyId)
	if companyID == nil || companyID == "" {
		companyID = c.Get(constants.HeaderCompanyId, "")
		if companyID == "" {
			return utils.JSONFail(c, http.StatusBadRequest, constants.CompanyRequired)
		}
		c.Locals(constants.ContextCompanyId, companyID)
	}
	return c.Next()
}
