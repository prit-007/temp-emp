package cli

import (
	"context"
	"os"
	"os/signal"
	"syscall"
	"time"

	"github.com/gofiber/fiber/v2"
	"github.com/redis/go-redis/v9"
	"github.com/spf13/cobra"
	"go.uber.org/zap"

	"github.com/employeepro/backend/config"
	"github.com/employeepro/backend/database"
	"github.com/employeepro/backend/pkg/events"
	"github.com/employeepro/backend/pkg/watermill"
	"github.com/employeepro/backend/routes"
)

func GetAPICommandDef(cfg config.AppConfig, logger *zap.Logger) cobra.Command {
	apiCommand := cobra.Command{
		Use:   "api",
		Short: "To start api",
		Long:  "To start api",
		RunE: func(cmd *cobra.Command, args []string) error {
			app := fiber.New(fiber.Config{
				ErrorHandler:          nil,
				DisableStartupMessage: !cfg.IsDevelopment,
			})

			db, err := database.Connect(cfg.DB)
			if err != nil {
				logger.Fatal("failed to connect to database", zap.Error(err))
				return err
			}
			logger.Info("database connected successfully")

			eventBus := events.NewEventBus(logger)

			err = eventBus.SubscribeAll()
			if err != nil {
				logger.Error("failed to subscribe event bus", zap.Error(err))
			}

			pub, err := watermill.InitPublisher(cfg, false)
			if err != nil {
				logger.Error("failed to initialize watermill publisher", zap.Error(err))
			}

			redisClient := redis.NewClient(&redis.Options{
				Addr: cfg.MQ.RedisHost,
			})

			_, cancel := context.WithCancel(context.Background())

			err = routes.Setup(app, db, logger, cfg, eventBus, pub)
			if err != nil {
				cancel()
				return err
			}

			interrupt := make(chan os.Signal, 1)
			signal.Notify(interrupt, syscall.SIGINT, syscall.SIGTERM)

			go func() {
				logger.Info("starting server", zap.String("addr", cfg.Port))
				if err := app.Listen(cfg.Port); err != nil {
					logger.Error("server listen error", zap.Error(err))
				}
			}()

			<-interrupt
			logger.Info("graceful shutdown initiated...")

			cancel()

			shutdownCtx, shutdownCancel := context.WithTimeout(context.Background(), 15*time.Second)
			defer shutdownCancel()

			if err := app.ShutdownWithContext(shutdownCtx); err != nil {
				logger.Error("HTTP server shutdown error", zap.Error(err))
			} else {
				logger.Info("HTTP server stopped gracefully")
			}

			if err := redisClient.Shutdown(shutdownCtx).Err(); err != nil {
				logger.Error("Redis shutdown error", zap.Error(err))
			} else {
				logger.Info("Redis client stopped gracefully")
			}

			if sqlDB, ok := db.Db.(interface{ Close() error }); ok {
				if err := sqlDB.Close(); err != nil {
					logger.Error("Database connection close error", zap.Error(err))
				} else {
					logger.Info("Database connection closed gracefully")
				}
			}

			if pub != nil {
				if err := pub.Close(); err != nil {
					logger.Error("Watermill publisher close error", zap.Error(err))
				} else {
					logger.Info("Watermill publisher closed gracefully")
				}
			}

			logger.Info("all services shut down gracefully")
			return nil
		},
	}
	return apiCommand
}
