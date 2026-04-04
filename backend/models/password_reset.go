package models

import (
	"database/sql"
	"time"

	"github.com/doug-martin/goqu/v9"
	"github.com/rs/xid"
)

const PasswordResetTable = "password_resets"

type PasswordReset struct {
	ID        string `json:"id"`
	UserID    string `json:"user_id" db:"user_id"`
	Token     string `json:"token" db:"token"`
	ExpiresAt string `json:"expires_at" db:"expires_at"`
	Used      bool   `json:"used" db:"used"`
	CreatedAt string `json:"created_at,omitempty" db:"created_at"`
}

type PasswordResetModel struct {
	db *goqu.Database
}

func InitPasswordResetModel(goqu *goqu.Database) (PasswordResetModel, error) {
	return PasswordResetModel{db: goqu}, nil
}

func (model *PasswordResetModel) CreateReset(reset PasswordReset) error {
	reset.ID = xid.New().String()
	reset.Used = false
	now := time.Now().Format("2006-01-02 15:04:05")
	reset.CreatedAt = now
	if reset.ExpiresAt == "" {
		reset.ExpiresAt = time.Now().Add(1 * time.Hour).Format("2006-01-02 15:04:05")
	}
	_, err := model.db.Insert(PasswordResetTable).Rows(goqu.Record{
		"id":         reset.ID,
		"user_id":    reset.UserID,
		"token":      reset.Token,
		"expires_at": reset.ExpiresAt,
		"used":       reset.Used,
		"created_at": reset.CreatedAt,
	}).Executor().Exec()
	return err
}

func (model *PasswordResetModel) GetByToken(token string) (PasswordReset, error) {
	reset := PasswordReset{}
	now := time.Now().Format("2006-01-02 15:04:05")
	found, err := model.db.From(PasswordResetTable).
		Where(goqu.Ex{"token": token, "used": false}).
		Where(goqu.C("expires_at").Gt(now)).
		ScanStruct(&reset)
	if err != nil {
		return reset, err
	}
	if !found {
		return reset, sql.ErrNoRows
	}
	return reset, nil
}

func (model *PasswordResetModel) MarkUsed(token string) error {
	_, err := model.db.Update(PasswordResetTable).Set(goqu.Record{
		"used": true,
	}).Where(goqu.Ex{"token": token}).Executor().Exec()
	return err
}

func (model *PasswordResetModel) DeleteExpired() error {
	now := time.Now().Format("2006-01-02 15:04:05")
	_, err := model.db.Delete(PasswordResetTable).
		Where(goqu.C("expires_at").Lt(now)).Executor().Exec()
	return err
}
