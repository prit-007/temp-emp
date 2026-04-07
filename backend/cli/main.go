package cli

import (
	"github.com/employeepro/backend/config"
	"github.com/spf13/cobra"
	"go.uber.org/zap"
)

func Init(cfg config.AppConfig, logger *zap.Logger) error {
	migrationCmd := GetMigrationCommandDef(cfg)
	apiCmd := GetAPICommandDef(cfg, logger)
	workerCmd := GetWorkerCommandDef(cfg, logger)

	rootCmd := &cobra.Command{Use: "employeepro"}
	rootCmd.AddCommand(&migrationCmd, &apiCmd, &workerCmd)
	return rootCmd.Execute()
}
