package services

import (
	"context"
	"errors"
	"time"

	"github.com/doug-martin/goqu/v9"

	"github.com/employeepro/backend/models"
)

type LocationService struct {
	locationModel   *models.LocationModel
	branchModel     *models.BranchModel
	userModel       *models.UserModel
	geofenceService *GeofenceService
	db              *goqu.Database
}

func NewLocationService(locationModel *models.LocationModel, branchModel *models.BranchModel, userModel *models.UserModel, db *goqu.Database) *LocationService {
	geofenceSvc := NewGeofenceService(branchModel, locationModel, userModel)
	return &LocationService{
		locationModel:   locationModel,
		branchModel:     branchModel,
		userModel:       userModel,
		geofenceService: geofenceSvc,
		db:              db,
	}
}

func (svc *LocationService) RecordLocation(ctx context.Context, ping models.LocationPing, companyID string) (models.LocationPing, error) {
	if ping.Latitude < -90 || ping.Latitude > 90 {
		return models.LocationPing{}, errors.New("invalid latitude: must be between -90 and 90")
	}
	if ping.Longitude < -180 || ping.Longitude > 180 {
		return models.LocationPing{}, errors.New("invalid longitude: must be between -180 and 180")
	}
	if ping.EmployeeID == "" {
		return models.LocationPing{}, errors.New("employee_id is required")
	}

	return svc.locationModel.InsertLocationPing(ping, companyID)
}

func (svc *LocationService) GetLatestLocation(ctx context.Context, employeeID string, companyID string) (models.LocationPing, error) {
	return svc.locationModel.GetLatestLocation(employeeID, companyID)
}

func (svc *LocationService) GetActiveEmployeeLocations(ctx context.Context, employeeIDs []string, companyID string) ([]models.LocationPing, error) {
	return svc.locationModel.GetActiveEmployeeLocations(employeeIDs, companyID)
}

func (svc *LocationService) GetEmployeeLocationHistory(ctx context.Context, employeeID string, since time.Time, companyID string) ([]models.LocationPing, error) {
	return svc.locationModel.GetEmployeeLocationHistory(employeeID, since, companyID)
}

// ValidateLocationWithGeofence validates location ping against geofence rules
func (svc *LocationService) ValidateLocationWithGeofence(ctx context.Context, employeeID, companyID string, latitude, longitude float64, isGeofenceStrict bool) (GeofenceValidationResult, error) {
	return svc.geofenceService.ValidatePunchLocation(ctx, employeeID, companyID, latitude, longitude, isGeofenceStrict)
}
