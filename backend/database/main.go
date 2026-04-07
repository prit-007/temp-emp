package database

import (
	"context"
	"database/sql"
	"errors"
	"strconv"

	"github.com/doug-martin/goqu/v9"
	_ "github.com/doug-martin/goqu/v9/dialect/postgres"
	_ "github.com/doug-martin/goqu/v9/dialect/sqlite3"
	_ "github.com/lib/pq"
	_ "github.com/mattn/go-sqlite3"

	"github.com/employeepro/backend/config"
)

var db *sql.DB
var dbURL string
var err error

const (
	POSTGRES = "postgres"
	SQLITE   = "sqlite3"
)

func Connect(cfg config.DBConfig) (*goqu.Database, error) {
	switch cfg.Dialect {
	case POSTGRES:
		return postgresDBConnection(cfg)
	case SQLITE:
		return sqliteDBConnection(cfg)
	default:
		return nil, errors.New("no suitable dialect found, only postgres and sqlite3 supported")
	}
}

func postgresDBConnection(cfg config.DBConfig) (*goqu.Database, error) {
	dbURL = "postgres://" + cfg.Username + ":" + cfg.Password + "@" + cfg.Host + ":" + strconv.Itoa(cfg.Port) + "/" + cfg.Db + "?" + cfg.QueryString
	if db == nil {
		db, err = sql.Open(POSTGRES, dbURL)
		if err != nil {
			return nil, err
		}
		return goqu.New(POSTGRES, db), err
	}
	return goqu.New(POSTGRES, db), err
}

func sqliteDBConnection(cfg config.DBConfig) (*goqu.Database, error) {
	filePath := cfg.SQLiteFilePath
	if filePath == "" {
		filePath = ":memory:"
	}
	sqliteDB, err := sql.Open(SQLITE, filePath)
	if err != nil {
		return nil, err
	}
	if _, err := sqliteDB.ExecContext(context.Background(), "PRAGMA foreign_keys = ON"); err != nil {
		_ = sqliteDB.Close()
		return nil, err
	}
	db := goqu.New(SQLITE, sqliteDB)
	return db, nil
}
