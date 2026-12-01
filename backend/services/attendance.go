package services

import (
	"context"
	"database/sql"
	"errors"
	"fmt"
	"time"

	"github.com/doug-martin/goqu/v9"
	"github.com/google/uuid"
	"github.com/redis/go-redis/v9"

	"github.com/employeepro/backend/constants"
	"github.com/employeepro/backend/models"
	"github.com/employeepro/backend/pkg/events"
)

type AttendanceService struct {
	attendanceModel *models.AttendanceModel
	db              *goqu.Database
	redis           *redis.Client
	events          *events.Events
}

func NewAttendanceService(attendanceModel *models.AttendanceModel, db *goqu.Database, redisClient *redis.Client, events *events.Events) *AttendanceService {
	return &AttendanceService{
		attendanceModel: attendanceModel,
		db:              db,
		redis:           redisClient,
		events:          events,
	}
}

func (svc *AttendanceService) PunchIn(ctx context.Context, employeeID string, companyID string) (string, error) {
	idempotencyKey := fmt.Sprintf("%s:in:%d", employeeID, time.Now().Unix())

	cacheKey := fmt.Sprintf("punch:%s", idempotencyKey)
	cached, err := svc.redis.Get(ctx, cacheKey).Result()
	if err == nil && cached != "" {
		return cached, nil
	}

	eventID := uuid.New().String()
	event := models.AttendanceEvent{
		ID:             eventID,
		EmployeeID:     employeeID,
		EventType:      "punch_in",
		EventTime:      time.Now(),
		IdempotencyKey: idempotencyKey,
	}

	_, err = svc.attendanceModel.InsertEvent(event, companyID)
	if err != nil {
		return "", fmt.Errorf("failed to insert event: %w", err)
	}

	err = svc.attendanceModel.UpsertSummary(employeeID, true, companyID)
	if err != nil {
		return "", fmt.Errorf("failed to update summary: %w", err)
	}

	svc.redis.Set(ctx, cacheKey, eventID, 24*time.Hour)

	svc.events.Publish(constants.EventAttendancePunched, map[string]interface{}{
		"employee_id": employeeID,
		"event_type":  "punch_in",
		"event_id":    eventID,
	})

	return eventID, nil
}

func (svc *AttendanceService) PunchOut(ctx context.Context, employeeID string, companyID string) (string, error) {
	idempotencyKey := fmt.Sprintf("%s:out:%d", employeeID, time.Now().Unix())

	eventID := uuid.New().String()
	event := models.AttendanceEvent{
		ID:             eventID,
		EmployeeID:     employeeID,
		EventType:      "punch_out",
		EventTime:      time.Now(),
		IdempotencyKey: idempotencyKey,
	}

	_, err := svc.attendanceModel.InsertEvent(event, companyID)
	if err != nil {
		return "", err
	}

	err = svc.attendanceModel.UpsertSummary(employeeID, false, companyID)
	if err != nil {
		return "", err
	}

	return eventID, nil
}

func (svc *AttendanceService) GetDailySummary(ctx context.Context, employeeID string, date string, companyID string) (models.AttendanceSummary, error) {
	return svc.attendanceModel.GetSummaryByDate(employeeID, date, companyID)
}

func (svc *AttendanceService) CalculateTotalHours(ctx context.Context, employeeID string, date time.Time, companyID string) (float64, error) {
	summary, err := svc.attendanceModel.GetSummaryByDate(employeeID, date.Format("2006-01-02"), companyID)
	if err != nil {
		if errors.Is(err, sql.ErrNoRows) {
			return 0, nil
		}
		return 0, err
	}

	if summary.PunchInTime.IsZero() || summary.PunchOutTime.IsZero() {
		return 0, nil
	}

	duration := summary.PunchOutTime.Sub(summary.PunchInTime)
	return duration.Hours(), nil
}
