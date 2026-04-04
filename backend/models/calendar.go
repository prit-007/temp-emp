package models

import (
	"database/sql"
	"time"

	"github.com/doug-martin/goqu/v9"
	"github.com/rs/xid"
)

const CalendarEventsTable = "calendar_events"
const RemindersTable = "reminders"

type CalendarEvent struct {
	ID          string     `json:"id"`
	CompanyID   string     `json:"company_id" db:"company_id"`
	Title       string     `json:"title" db:"title"`
	Description string     `json:"description,omitempty" db:"description"`
	EventType   string     `json:"event_type" db:"event_type"`
	StartDate   time.Time  `json:"start_date" db:"start_date"`
	EndDate     *time.Time `json:"end_date,omitempty" db:"end_date"`
	IsAllDay    bool       `json:"is_all_day" db:"is_all_day"`
	Color       string     `json:"color" db:"color"`
	CreatedBy   string     `json:"created_by,omitempty" db:"created_by"`
	CreatedAt   time.Time  `json:"created_at,omitempty" db:"created_at"`
}

type Reminder struct {
	ID           string    `json:"id"`
	CompanyID    string    `json:"company_id" db:"company_id"`
	UserID       string    `json:"user_id" db:"user_id"`
	Title        string    `json:"title" db:"title"`
	Message      string    `json:"message,omitempty" db:"message"`
	ReminderType string    `json:"reminder_type" db:"reminder_type"`
	ScheduledAt  time.Time `json:"scheduled_at" db:"scheduled_at"`
	IsSent       bool      `json:"is_sent" db:"is_sent"`
	IsRead       bool      `json:"is_read" db:"is_read"`
	ReferenceID  string    `json:"reference_id,omitempty" db:"reference_id"`
	CreatedAt    time.Time `json:"created_at,omitempty" db:"created_at"`
}

type CalendarModel struct {
	db *goqu.Database
}

func InitCalendarModel(goqu *goqu.Database) (CalendarModel, error) {
	return CalendarModel{db: goqu}, nil
}

func (model *CalendarModel) GetEventsByCompany(companyID string, startDate, endDate time.Time) ([]CalendarEvent, error) {
	var events []CalendarEvent
	err := model.db.From(CalendarEventsTable).
		Where(
			goqu.C("company_id").Eq(companyID),
			goqu.C("start_date").Gte(startDate.Format("2006-01-02")),
			goqu.C("start_date").Lte(endDate.Format("2006-01-02")),
		).
		Order(goqu.C("start_date").Asc()).
		ScanStructs(&events)
	return events, err
}

func (model *CalendarModel) CreateEvent(event CalendarEvent) (CalendarEvent, error) {
	event.ID = xid.New().String()
	event.CreatedAt = time.Now()
	_, err := model.db.Insert(CalendarEventsTable).Rows(goqu.Record{
		"id":          event.ID,
		"company_id":  event.CompanyID,
		"title":       event.Title,
		"description": event.Description,
		"event_type":  event.EventType,
		"start_date":  event.StartDate.Format("2006-01-02"),
		"end_date":    event.EndDate,
		"is_all_day":  event.IsAllDay,
		"color":       event.Color,
		"created_by":  event.CreatedBy,
		"created_at":  event.CreatedAt,
	}).Executor().Exec()
	if err != nil {
		return event, err
	}
	return model.GetEventByID(event.ID)
}

func (model *CalendarModel) GetEventByID(id string) (CalendarEvent, error) {
	event := CalendarEvent{}
	found, err := model.db.From(CalendarEventsTable).Where(goqu.Ex{"id": id}).ScanStruct(&event)
	if err != nil {
		return event, err
	}
	if !found {
		return event, sql.ErrNoRows
	}
	return event, nil
}

func (model *CalendarModel) UpdateEvent(id string, updates map[string]interface{}) error {
	updates["updated_at"] = time.Now()
	_, err := model.db.Update(CalendarEventsTable).Set(updates).
		Where(goqu.Ex{"id": id}).Executor().Exec()
	return err
}

func (model *CalendarModel) DeleteEvent(id string) error {
	_, err := model.db.Delete(CalendarEventsTable).Where(goqu.Ex{"id": id}).Executor().Exec()
	return err
}

func (model *CalendarModel) GetPendingReminders(userID string, now time.Time) ([]Reminder, error) {
	var reminders []Reminder
	err := model.db.From(RemindersTable).
		Where(
			goqu.C("user_id").Eq(userID),
			goqu.C("is_sent").Eq(false),
			goqu.C("scheduled_at").Lte(now),
		).
		Order(goqu.C("scheduled_at").Asc()).
		ScanStructs(&reminders)
	return reminders, err
}

func (model *CalendarModel) CreateReminder(reminder Reminder) error {
	reminder.ID = xid.New().String()
	reminder.CreatedAt = time.Now()
	_, err := model.db.Insert(RemindersTable).Rows(goqu.Record{
		"id":            reminder.ID,
		"company_id":    reminder.CompanyID,
		"user_id":       reminder.UserID,
		"title":         reminder.Title,
		"message":       reminder.Message,
		"reminder_type": reminder.ReminderType,
		"scheduled_at":  reminder.ScheduledAt,
		"is_sent":       reminder.IsSent,
		"is_read":       reminder.IsRead,
		"reference_id":  reminder.ReferenceID,
		"created_at":    reminder.CreatedAt,
	}).Executor().Exec()
	return err
}

func (model *CalendarModel) MarkReminderSent(id string) error {
	_, err := model.db.Update(RemindersTable).Set(goqu.Record{
		"is_sent": true,
	}).Where(goqu.Ex{"id": id}).Executor().Exec()
	return err
}

func (model *CalendarModel) MarkReminderRead(id string) error {
	_, err := model.db.Update(RemindersTable).Set(goqu.Record{
		"is_read": true,
	}).Where(goqu.Ex{"id": id}).Executor().Exec()
	return err
}

func (model *CalendarModel) GetUserReminders(userID string) ([]Reminder, error) {
	var reminders []Reminder
	err := model.db.From(RemindersTable).
		Where(goqu.Ex{"user_id": userID}).
		Order(goqu.C("scheduled_at").Desc()).
		ScanStructs(&reminders)
	return reminders, err
}
