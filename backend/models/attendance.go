package models

import (
	"database/sql"
	"time"

	"github.com/doug-martin/goqu/v9"
	"github.com/rs/xid"
)

const AttendanceEventsTable = "attendance_events"
const AttendanceSummariesTable = "attendance_summaries"

type AttendanceEvent struct {
	ID             string    `json:"id"`
	EmployeeID     string    `json:"employee_id" db:"employee_id"`
	EventType      string    `json:"event_type" db:"event_type"`
	EventTime      time.Time `json:"event_time" db:"event_time"`
	Location       string    `json:"location,omitempty" db:"location"`
	IdempotencyKey string    `json:"idempotency_key" db:"idempotency_key"`
	CreatedAt      time.Time `json:"created_at,omitempty" db:"created_at"`
}

type AttendanceSummary struct {
	ID           string    `json:"id"`
	EmployeeID   string    `json:"employee_id" db:"employee_id"`
	Date         time.Time `json:"date" db:"date"`
	PunchInTime  time.Time `json:"punch_in_time,omitempty" db:"punch_in_time"`
	PunchOutTime time.Time `json:"punch_out_time,omitempty" db:"punch_out_time"`
	TotalHours   float64   `json:"total_hours,omitempty" db:"total_hours"`
	BreakMinutes int       `json:"break_minutes,omitempty" db:"break_minutes"`
	Status       string    `json:"status" db:"status"`
	CreatedAt    time.Time `json:"created_at,omitempty" db:"created_at"`
}

type AttendanceModel struct {
	db *goqu.Database
}

func InitAttendanceModel(goqu *goqu.Database) (AttendanceModel, error) {
	return AttendanceModel{db: goqu}, nil
}

func (model *AttendanceModel) InsertEvent(event AttendanceEvent, companyID string) (AttendanceEvent, error) {
	event.ID = xid.New().String()
	event.CreatedAt = time.Now()
	_, err := model.db.Insert(AttendanceEventsTable).Rows(goqu.Record{
		"id":              event.ID,
		"employee_id":     event.EmployeeID,
		"event_type":      event.EventType,
		"event_time":      event.EventTime,
		"location":        event.Location,
		"idempotency_key": event.IdempotencyKey,
		"created_at":      event.CreatedAt,
		"company_id":      companyID,
	}).Executor().Exec()
	return event, err
}

func (model *AttendanceModel) UpsertSummary(employeeID string, punchIn bool, companyID string) error {
	now := time.Now()
	if punchIn {
		_, err := model.db.Insert(AttendanceSummariesTable).Rows(goqu.Record{
			"id":            xid.New().String(),
			"employee_id":   employeeID,
			"date":          now.Format("2006-01-02"),
			"punch_in_time": now,
			"status":        "present",
			"company_id":    companyID,
		}).OnConflict(goqu.DoUpdate("employee_id, date", goqu.Record{
			"punch_in_time": now,
		})).Executor().Exec()
		return err
	}
	_, err := model.db.Update(AttendanceSummariesTable).Set(goqu.Record{
		"punch_out_time": now,
	}).Where(goqu.C("employee_id").Eq(employeeID), goqu.C("date").Eq(now.Format("2006-01-02")), goqu.C("company_id").Eq(companyID)).Executor().Exec()
	return err
}

func (model *AttendanceModel) GetSummaryByDate(employeeID string, date string, companyID string) (AttendanceSummary, error) {
	summary := AttendanceSummary{}
	found, err := model.db.From(AttendanceSummariesTable).Where(
		goqu.C("employee_id").Eq(employeeID),
		goqu.C("date").Eq(date),
		goqu.C("company_id").Eq(companyID),
	).ScanStruct(&summary)
	if err != nil {
		return summary, err
	}
	if !found {
		return summary, sql.ErrNoRows
	}
	return summary, nil
}
