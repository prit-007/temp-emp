package models

import (
	"time"

	"github.com/doug-martin/goqu/v9"
	"github.com/rs/xid"
)

const LocationTrackingTable = "location_tracking"

type LocationPing struct {
	ID         string    `json:"id"`
	EmployeeID string    `json:"employee_id" db:"employee_id"`
	Latitude   float64   `json:"latitude" db:"latitude"`
	Longitude  float64   `json:"longitude" db:"longitude"`
	Accuracy   float64   `json:"accuracy,omitempty" db:"accuracy"`
	Timestamp  time.Time `json:"timestamp" db:"timestamp"`
	CreatedAt  time.Time `json:"created_at,omitempty" db:"created_at"`
}

type LocationModel struct {
	db *goqu.Database
}

func InitLocationModel(goqu *goqu.Database) (LocationModel, error) {
	return LocationModel{db: goqu}, nil
}

func (model *LocationModel) InsertLocationPing(ping LocationPing, companyID string) (LocationPing, error) {
	ping.ID = xid.New().String()
	ping.CreatedAt = time.Now()

	_, err := model.db.Insert(LocationTrackingTable).Rows(goqu.Record{
		"id":          ping.ID,
		"employee_id": ping.EmployeeID,
		"latitude":    ping.Latitude,
		"longitude":   ping.Longitude,
		"accuracy":    ping.Accuracy,
		"timestamp":   ping.Timestamp,
		"created_at":  ping.CreatedAt,
		"company_id":  companyID,
	}).Executor().Exec()
	return ping, err
}

func (model *LocationModel) GetLatestLocation(employeeID string, companyID string) (LocationPing, error) {
	ping := LocationPing{}
	found, err := model.db.From(LocationTrackingTable).
		Where(goqu.Ex{"employee_id": employeeID, "company_id": companyID}).
		Order(goqu.C("timestamp").Desc()).
		Limit(1).
		ScanStruct(&ping)
	if err != nil {
		return ping, err
	}
	if !found {
		return ping, nil
	}
	return ping, nil
}

func (model *LocationModel) GetActiveEmployeeLocations(employeeIDs []string, companyID string) ([]LocationPing, error) {
	var pings []LocationPing
	err := model.db.From(LocationTrackingTable).
		Where(goqu.Ex{
			"employee_id": employeeIDs,
			"company_id":  companyID,
			"timestamp":   goqu.Op{"gte": time.Now().Add(-30 * time.Minute)},
		}).
		Order(goqu.C("timestamp").Desc()).
		ScanStructs(&pings)
	if err != nil {
		return nil, err
	}

	latest := make(map[string]LocationPing)
	for _, ping := range pings {
		if _, exists := latest[ping.EmployeeID]; !exists {
			latest[ping.EmployeeID] = ping
		}
	}

	result := make([]LocationPing, 0, len(latest))
	for _, ping := range latest {
		result = append(result, ping)
	}
	return result, nil
}

func (model *LocationModel) GetEmployeeLocationHistory(employeeID string, since time.Time, companyID string) ([]LocationPing, error) {
	var pings []LocationPing
	err := model.db.From(LocationTrackingTable).
		Where(goqu.Ex{
			"employee_id": employeeID,
			"company_id":  companyID,
			"timestamp":   goqu.Op{"gte": since},
		}).
		Order(goqu.C("timestamp").Asc()).
		ScanStructs(&pings)
	return pings, err
}
