package models

import (
	"database/sql"
	"time"

	"github.com/doug-martin/goqu/v9"
	"github.com/rs/xid"
)

const EmailQueueTable = "email_queue"

type EmailQueue struct {
	ID           string  `json:"id" db:"id"`
	CompanyID    *string `json:"company_id" db:"company_id"`
	ToEmail      string  `json:"to_email" db:"to_email"`
	ToName       *string `json:"to_name" db:"to_name"`
	FromEmail    string  `json:"from_email" db:"from_email"`
	FromName     *string `json:"from_name" db:"from_name"`
	Subject      string  `json:"subject" db:"subject"`
	Body         string  `json:"body" db:"body"`
	BodyHTML     *string `json:"body_html" db:"body_html"`
	Status       string  `json:"status" db:"status"`
	Attempts     int     `json:"attempts" db:"attempts"`
	MaxAttempts  int     `json:"max_attempts" db:"max_attempts"`
	ScheduledAt  *string `json:"scheduled_at" db:"scheduled_at"`
	SentAt       *string `json:"sent_at" db:"sent_at"`
	CreatedAt    string  `json:"created_at" db:"created_at"`
	UpdatedAt    string  `json:"updated_at" db:"updated_at"`
	ErrorMessage *string `json:"error_message" db:"error_message"`
}

type EmailQueueModel struct {
	db *goqu.Database
}

func InitEmailQueueModel(db *goqu.Database) (EmailQueueModel, error) {
	return EmailQueueModel{db: db}, nil
}

func (model *EmailQueueModel) Create(email EmailQueue) error {
	email.ID = xid.New().String()
	now := time.Now().Format("2006-01-02 15:04:05")
	email.CreatedAt = now
	email.UpdatedAt = now
	if email.Status == "" {
		email.Status = "pending"
	}
	if email.MaxAttempts == 0 {
		email.MaxAttempts = 3
	}

	_, err := model.db.Insert(EmailQueueTable).Rows(goqu.Record{
		"id":           email.ID,
		"company_id":   email.CompanyID,
		"to_email":     email.ToEmail,
		"to_name":      email.ToName,
		"from_email":   email.FromEmail,
		"from_name":    email.FromName,
		"subject":      email.Subject,
		"body":         email.Body,
		"body_html":    email.BodyHTML,
		"status":       email.Status,
		"attempts":     email.Attempts,
		"max_attempts": email.MaxAttempts,
		"scheduled_at": email.ScheduledAt,
		"created_at":   email.CreatedAt,
		"updated_at":   email.UpdatedAt,
	}).Executor().Exec()
	return err
}

func (model *EmailQueueModel) GetPending(limit int) ([]EmailQueue, error) {
	emails := []EmailQueue{}
	query := model.db.From(EmailQueueTable).
		Where(goqu.Ex{"status": "pending"}).
		Order(goqu.C("created_at").Asc())

	if limit > 0 {
		query = query.Limit(uint(limit))
	}

	err := query.ScanStructs(&emails)
	return emails, err
}

func (model *EmailQueueModel) MarkSent(id string) error {
	now := time.Now().Format("2006-01-02 15:04:05")
	_, err := model.db.Update(EmailQueueTable).
		Set(goqu.Record{
			"status":     "sent",
			"sent_at":    now,
			"updated_at": now,
		}).
		Where(goqu.Ex{"id": id}).
		Executor().Exec()
	return err
}

func (model *EmailQueueModel) MarkFailed(id, errorMsg string) error {
	now := time.Now().Format("2006-01-02 15:04:05")
	_, err := model.db.Update(EmailQueueTable).
		Set(goqu.Record{
			"status":        "failed",
			"attempts":      goqu.Literal("attempts + 1"),
			"error_message": errorMsg,
			"updated_at":    now,
		}).
		Where(goqu.Ex{"id": id}).
		Executor().Exec()
	return err
}

func (model *EmailQueueModel) GetByID(id string) (EmailQueue, error) {
	email := EmailQueue{}
	found, err := model.db.From(EmailQueueTable).
		Where(goqu.Ex{"id": id}).
		ScanStruct(&email)
	if err != nil {
		return email, err
	}
	if !found {
		return email, sql.ErrNoRows
	}
	return email, nil
}

func (model *EmailQueueModel) DeleteOld() error {
	_, err := model.db.Delete(EmailQueueTable).
		Where(goqu.Ex{"status": "sent"}).
		Executor().Exec()
	return err
}
