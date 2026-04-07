package cli

import (
	"github.com/spf13/cobra"
	"go.uber.org/zap"

	"github.com/employeepro/backend/config"
)

func Init(cfg config.AppConfig, logger *zap.Logger) error {
	migrationCmd := GetMigrationCommandDef(cfg)
	apiCmd := GetAPICommandDef(cfg, logger)
	workerCmd := GetWorkerCommandDef(cfg, logger)

	rootCmd := &cobra.Command{Use: "employeepro"}
	rootCmd.AddCommand(&migrationCmd, &apiCmd, &workerCmd)
	return rootCmd.Execute()
}
