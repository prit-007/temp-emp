package middlewares

import (
	"net/http"

	"github.com/gofiber/fiber/v2"
	"go.uber.org/zap"

	apperr "github.com/employeepro/backend/pkg/errors"
	"github.com/employeepro/backend/utils"
)

func ErrorHandler(logger *zap.Logger) fiber.ErrorHandler {
	return func(c *fiber.Ctx, err error) error {
		if appErr := apperr.GetAppError(err); appErr != nil {
			logger.Error("app error",
				zap.String("code", string(appErr.Code)),
				zap.String("message", appErr.Message),
				zap.Error(appErr.Err),
			)
			return utils.JSONFail(c, appErr.StatusCode, map[string]interface{}{
				"code":    appErr.Code,
				"message": appErr.Message,
				"details": appErr.Details,
			})
		}

		logger.Error("unhandled error",
			zap.Error(err),
			zap.String("path", c.Path()),
			zap.String("method", c.Method()),
		)

		return utils.JSONError(c, http.StatusInternalServerError, "internal server error")
	}
}

func PanicRecovery(logger *zap.Logger) fiber.Handler {
	return func(c *fiber.Ctx) error {
		defer func() {
			if r := recover(); r != nil {
				logger.Error("panic recovered",
					zap.Any("panic", r),
					zap.String("path", c.Path()),
					zap.String("method", c.Method()),
				)
				c.Status(http.StatusInternalServerError)
				_ = c.JSON(fiber.Map{
					"status":  "error",
					"message": "internal server error",
				})
			}
		}()
		return c.Next()
	}
}
