package services

import (
	"context"
	"time"

	"github.com/doug-martin/goqu/v9"

	"github.com/employeepro/backend/models"
)

type CalendarService struct {
	calendarModel *models.CalendarModel
	db            *goqu.Database
}

func NewCalendarService(calendarModel *models.CalendarModel, db *goqu.Database) *CalendarService {
	return &CalendarService{
		calendarModel: calendarModel,
		db:            db,
	}
}

func (svc *CalendarService) GetEvents(ctx context.Context, companyID string, startDate, endDate time.Time) ([]models.CalendarEvent, error) {
	return svc.calendarModel.GetEventsByCompany(companyID, startDate, endDate)
}

func (svc *CalendarService) CreateEvent(ctx context.Context, event models.CalendarEvent) (models.CalendarEvent, error) {
	return svc.calendarModel.CreateEvent(event)
}

func (svc *CalendarService) UpdateEvent(ctx context.Context, id string, updates map[string]interface{}) error {
	return svc.calendarModel.UpdateEvent(id, updates)
}

func (svc *CalendarService) DeleteEvent(ctx context.Context, id string) error {
	return svc.calendarModel.DeleteEvent(id)
}

func (svc *CalendarService) GetUserReminders(ctx context.Context, userID string) ([]models.Reminder, error) {
	return svc.calendarModel.GetUserReminders(userID)
}

func (svc *CalendarService) CreateReminder(ctx context.Context, reminder models.Reminder) error {
	return svc.calendarModel.CreateReminder(reminder)
}

func (svc *CalendarService) MarkReminderRead(ctx context.Context, id string) error {
	return svc.calendarModel.MarkReminderRead(id)
}
