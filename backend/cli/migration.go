package cli

import (
	"database/sql"
	"log"
	"strconv"

	"github.com/employeepro/backend/config"
	_ "github.com/lib/pq"
	migrate "github.com/rubenv/sql-migrate"
	"github.com/spf13/cobra"
)

func GetMigrationCommandDef(cfg config.AppConfig) cobra.Command {
	migrationCmd := cobra.Command{
		Use:   "migrate",
		Short: "Database migrations",
	}

	upCmd := cobra.Command{
		Use:   "up",
		Short: "Run migrations up",
		RunE: func(cmd *cobra.Command, args []string) error {
			db, err := connectDB(cfg)
			if err != nil {
				return err
			}
			migrations := &migrate.FileMigrationSource{
				Dir: "database/migrations",
			}
			n, err := migrate.Exec(db, "postgres", migrations, migrate.Up)
			if err != nil {
				return err
			}
			log.Printf("Applied %d migrations!", n)
			return nil
		},
	}

	downCmd := cobra.Command{
		Use:   "down",
		Short: "Run migrations down",
		RunE: func(cmd *cobra.Command, args []string) error {
			db, err := connectDB(cfg)
			if err != nil {
				return err
			}
			migrations := &migrate.FileMigrationSource{
				Dir: "database/migrations",
			}
			n, err := migrate.Exec(db, "postgres", migrations, migrate.Down)
			if err != nil {
				return err
			}
			log.Printf("Reverted %d migrations!", n)
			return nil
		},
	}

	migrationCmd.AddCommand(&upCmd, &downCmd)
	return migrationCmd
}

func connectDB(cfg config.AppConfig) (*sql.DB, error) {
	dbURL := "postgres://" + cfg.DB.Username + ":" + cfg.DB.Password + "@" + cfg.DB.Host + ":" + strconv.Itoa(cfg.DB.Port) + "/" + cfg.DB.Db + "?" + cfg.DB.QueryString
	return sql.Open("postgres", dbURL)
}
