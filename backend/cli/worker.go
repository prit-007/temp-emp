package cli

import (
	"context"
	"os"
	"os/signal"
	"syscall"

	"github.com/spf13/cobra"
	"go.uber.org/zap"

	"github.com/employeepro/backend/cli/workers"
	"github.com/employeepro/backend/config"
)

func GetWorkerCommandDef(cfg config.AppConfig, logger *zap.Logger) cobra.Command {
	workerCmd := cobra.Command{
		Use:   "worker",
		Short: "Run background worker for message processing",
		Long:  `Start the background worker that processes messages from the message queue`,
		RunE: func(cmd *cobra.Command, args []string) error {
			return runWorker(cfg, logger)
		},
	}
	return workerCmd
}

func runWorker(cfg config.AppConfig, logger *zap.Logger) error {
	ctx, cancel := context.WithCancel(context.Background())
	defer cancel()

	sigChan := make(chan os.Signal, 1)
	signal.Notify(sigChan, syscall.SIGINT, syscall.SIGTERM)

	go func() {
		<-sigChan
		logger.Info("shutdown signal received, stopping worker...")
		cancel()
	}()

	attWorker := workers.NewAttendanceWorker()

	logger.Info("starting worker", zap.String("worker", attWorker.Name()))
	err := workers.RunWorker(ctx, cfg, logger, attWorker)
	if err != nil {
		logger.Error("worker failed", zap.Error(err))
		return err
	}

	return nil
}
