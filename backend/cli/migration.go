package cli

import (
	"context"
	"database/sql"
	"fmt"
	"strconv"
	"time"

	_ "github.com/lib/pq"
	migrate "github.com/rubenv/sql-migrate"
	"github.com/spf13/cobra"

	"github.com/employeepro/backend/config"
)

type migrationRecord struct {
	ID         string
	ExecutedAt time.Time
}

func getAppliedMigrations(db *sql.DB) ([]migrationRecord, error) {
	ctx := context.Background()
	rows, err := db.QueryContext(ctx, "SELECT id, executed_at FROM gorp_migrations ORDER BY id")
	if err != nil {
		return nil, err
	}
	defer func() { _ = rows.Close() }()

	var records []migrationRecord
	for rows.Next() {
		var r migrationRecord
		if err := rows.Scan(&r.ID, &r.ExecutedAt); err != nil {
			return nil, err
		}
		records = append(records, r)
	}
	return records, rows.Err()
}

func GetMigrationCommandDef(cfg config.AppConfig) cobra.Command {
	migrationCmd := cobra.Command{
		Use:   "migrate",
		Short: "Database migrations",
	}

	upCmd := cobra.Command{
		Use:   "up [steps]",
		Short: "Run migrations up (optionally limit steps)",
		Args:  cobra.MaximumNArgs(1),
		RunE: func(cmd *cobra.Command, args []string) error {
			db, err := connectDB(cfg)
			if err != nil {
				return err
			}
			defer func() { _ = db.Close() }()

			migrations := &migrate.FileMigrationSource{
				Dir: "database/migrations",
			}

			var n int
			if len(args) > 0 {
				steps, parseErr := strconv.Atoi(args[0])
				if parseErr != nil || steps < 1 {
					return fmt.Errorf("invalid step count: %s (must be positive integer)", args[0])
				}
				n, err = migrate.ExecMax(db, "postgres", migrations, migrate.Up, steps)
				if err != nil {
					return err
				}
				logInfo("Applied %d migration(s) successfully", n)
			} else {
				n, err = migrate.Exec(db, "postgres", migrations, migrate.Up)
				if err != nil {
					return err
				}
				logInfo("Applied %d migration(s) — all up to date", n)
			}
			return nil
		},
	}

	downCmd := cobra.Command{
		Use:   "down [steps]",
		Short: "Run migrations down (optionally limit steps, default: 1)",
		Args:  cobra.MaximumNArgs(1),
		RunE: func(cmd *cobra.Command, args []string) error {
			db, err := connectDB(cfg)
			if err != nil {
				return err
			}
			defer func() { _ = db.Close() }()

			migrations := &migrate.FileMigrationSource{
				Dir: "database/migrations",
			}

			steps := 1
			if len(args) > 0 {
				steps, err = strconv.Atoi(args[0])
				if err != nil || steps < 1 {
					return fmt.Errorf("invalid step count: %s (must be positive integer)", args[0])
				}
			}

			logInfo("Reverting %d migration(s)...", steps)
			n, err := migrate.ExecMax(db, "postgres", migrations, migrate.Down, steps)
			if err != nil {
				return fmt.Errorf("failed to revert migrations: %w", err)
			}
			if n == 0 {
				logWarn("No migrations to revert")
			} else {
				logInfo("Reverted %d migration(s) successfully", n)
			}
			return nil
		},
	}

	statusCmd := cobra.Command{
		Use:   "status",
		Short: "Show migration status",
		RunE: func(cmd *cobra.Command, args []string) error {
			db, err := connectDB(cfg)
			if err != nil {
				return err
			}
			defer func() { _ = db.Close() }()

			migrations := &migrate.FileMigrationSource{
				Dir: "database/migrations",
			}

			migs, err := migrations.FindMigrations()
			if err != nil {
				return fmt.Errorf("failed to find migrations: %w", err)
			}

			applied, err := getAppliedMigrations(db)
			if err != nil {
				return fmt.Errorf("failed to get applied migrations: %w", err)
			}

			appliedSet := make(map[string]bool)
			for _, a := range applied {
				appliedSet[a.ID] = true
			}

			fmt.Println()
			fmt.Printf("%-55s %-10s %s\n", "MIGRATION", "STATUS", "APPLIED AT")
			fmt.Println("──────────────────────────────────────────────────────────────────────────────────────")

			for _, m := range migs {
				status := "pending"
				appliedAt := "-"
				if appliedSet[m.Id] {
					status = "applied"
					for _, a := range applied {
						if a.ID == m.Id {
							appliedAt = a.ExecutedAt.Format("2006-01-02 15:04:05")
							break
						}
					}
				}
				fmt.Printf("%-55s %-10s %s\n", m.Id, status, appliedAt)
			}
			fmt.Println()
			fmt.Printf("Total: %d | Applied: %d | Pending: %d\n",
				len(migs), len(appliedSet), len(migs)-len(appliedSet))
			fmt.Println()
			return nil
		},
	}

	redoCmd := cobra.Command{
		Use:   "redo",
		Short: "Rollback the last migration and re-apply it",
		RunE: func(cmd *cobra.Command, args []string) error {
			db, err := connectDB(cfg)
			if err != nil {
				return err
			}
			defer func() { _ = db.Close() }()

			migrations := &migrate.FileMigrationSource{
				Dir: "database/migrations",
			}

			// Rollback 1
			n, err := migrate.ExecMax(db, "postgres", migrations, migrate.Down, 1)
			if err != nil {
				return fmt.Errorf("failed to rollback: %w", err)
			}
			if n == 0 {
				logWarn("No migrations to redo")
				return nil
			}

			// Re-apply 1
			_, err = migrate.ExecMax(db, "postgres", migrations, migrate.Up, 1)
			if err != nil {
				return fmt.Errorf("failed to re-apply migration: %w", err)
			}

			logInfo("Redid last migration successfully")
			return nil
		},
	}

	migrationCmd.AddCommand(&upCmd, &downCmd, &statusCmd, &redoCmd)
	return migrationCmd
}

func connectDB(cfg config.AppConfig) (*sql.DB, error) {
	dbURL := "postgres://" + cfg.DB.Username + ":" + cfg.DB.Password + "@" + cfg.DB.Host + ":" + strconv.Itoa(cfg.DB.Port) + "/" + cfg.DB.Db + "?" + cfg.DB.QueryString
	return sql.Open("postgres", dbURL)
}

func logInfo(format string, args ...interface{}) {
	fmt.Printf("[INFO]  %s %s\n", time.Now().Format("15:04:05"), fmt.Sprintf(format, args...))
}

func logWarn(format string, args ...interface{}) {
	fmt.Printf("[WARN]  %s %s\n", time.Now().Format("15:04:05"), fmt.Sprintf(format, args...))
}
