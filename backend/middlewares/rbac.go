package middlewares

import (
	"net/http"

	"github.com/gofiber/fiber/v2"
	"go.uber.org/zap"

	"github.com/employeepro/backend/constants"
	"github.com/employeepro/backend/pkg/jwt"
	"github.com/employeepro/backend/utils"
)

func (m *Middleware) RequireRole(roles ...string) fiber.Handler {
	return func(c *fiber.Ctx) error {
		token := c.Cookies(constants.CookieUser, "")
		if token == "" {
			return utils.JSONFail(c, http.StatusUnauthorized, constants.Unauthenticated)
		}

		claims, err := jwt.ParseToken(m.config, token)
		if err != nil {
			m.logger.Error("error while parsing token in RBAC", zap.Error(err))
			return utils.JSONFail(c, http.StatusUnauthorized, constants.Unauthenticated)
		}

		roleVal, ok := claims.Get("role")
		if !ok || roleVal == nil {
			m.logger.Warn("no role claim found in token")
			return utils.JSONFail(c, http.StatusForbidden, "insufficient permissions")
		}

		userRole, ok := roleVal.(string)
		if !ok {
			m.logger.Warn("role claim is not a string")
			return utils.JSONFail(c, http.StatusForbidden, "insufficient permissions")
		}

		for _, role := range roles {
			if userRole == role {
				return c.Next()
			}
		}

		return utils.JSONFail(c, http.StatusForbidden, "insufficient permissions")
	}
}

func (m *Middleware) RequireAdmin() fiber.Handler {
	return m.RequireRole("owner", "admin")
}

func (m *Middleware) RequireManager() fiber.Handler {
	return m.RequireRole("owner", "admin", "manager")
}
