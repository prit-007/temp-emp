package services

import (
	"context"
	"testing"

	"github.com/doug-martin/goqu/v9"
	"github.com/stretchr/testify/assert"

	"github.com/employeepro/backend/models"
	"github.com/employeepro/backend/testutil"
)

func TestGeofenceService_DistanceMeters(t *testing.T) {
	svc := NewGeofenceService(nil, nil, nil)

	tests := []struct {
		name        string
		lat1, lon1  float64
		lat2, lon2  float64
		expectedMin float64
		expectedMax float64
	}{
		{
			name: "Same coordinates",
			lat1: 40.7128, lon1: -74.0060,
			lat2: 40.7128, lon2: -74.0060,
			expectedMin: 0, expectedMax: 1,
		},
		{
			name: "New York to Los Angeles (~3944 km)",
			lat1: 40.7128, lon1: -74.0060,
			lat2: 34.0522, lon2: -118.2437,
			expectedMin: 3900000, expectedMax: 3950000,
		},
		{
			name: "1 km apart (approx)",
			lat1: 40.7128, lon1: -74.0060,
			lat2: 40.7228, lon2: -74.0060,
			expectedMin: 900, expectedMax: 1200,
		},
	}

	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			distance := svc.DistanceMeters(tt.lat1, tt.lon1, tt.lat2, tt.lon2)
			assert.GreaterOrEqual(t, distance, tt.expectedMin, "distance should be >= expectedMin")
			assert.LessOrEqual(t, distance, tt.expectedMax, "distance should be <= expectedMax")
		})
	}
}

func TestGeofenceService_IsWithinGeofence(t *testing.T) {
	svc := NewGeofenceService(nil, nil, nil)

	branch := models.Branch{
		ID:           "branch1",
		Name:         "HQ",
		Latitude:     40.7128,
		Longitude:    -74.0060,
		RadiusMeters: 500,
	}

	tests := []struct {
		name           string
		lat, lon       float64
		branch         models.Branch
		expectedResult bool
	}{
		{
			name: "Within geofence",
			lat:  40.7128, lon: -74.0060,
			branch:         branch,
			expectedResult: true,
		},
		{
			name: "At boundary (approx 500m away)",
			lat:  40.71729, lon: -74.0060,
			branch:         branch,
			expectedResult: true,
		},
		{
			name: "Outside geofence",
			lat:  34.0522, lon: -118.2437,
			branch:         branch,
			expectedResult: false,
		},
	}

	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			result := svc.IsWithinGeofence(tt.lat, tt.lon, tt.branch)
			assert.Equal(t, tt.expectedResult, result)
		})
	}
}

func TestGeofenceService_ValidatePunchLocation(t *testing.T) {
	db, teardown := testutil.SetupTestDB(t)
	defer teardown()

	branchModel, _ := models.InitBranchModel(db)
	locationModel, _ := models.InitLocationModel(db)
	userModel, _ := models.InitUserModel(db)

	svc := NewGeofenceService(&branchModel, &locationModel, &userModel)

	// Create test fixtures
	fixtures, err := testutil.CreateTestFixtures(db)
	assert.NoError(t, err)

	companyID := fixtures.CompanyID

	// Create branch with geofence
	branch, _ := branchModel.Create(models.Branch{
		CompanyID:    companyID,
		Name:         "HQ",
		Latitude:     40.7128,
		Longitude:    -74.0060,
		RadiusMeters: 500,
		IsActive:     true,
	})

	// Assign branch to employee
	_, err = db.Update(models.UserTable).
		Set(goqu.Record{"branch_id": branch.ID}).
		Where(goqu.Ex{"id": fixtures.Employee.ID}).
		Executor().Exec()
	assert.NoError(t, err)

	tests := []struct {
		name             string
		employeeID       string
		lat, lon         float64
		isGeofenceStrict bool
		expectedValid    bool
		shouldError      bool
	}{
		{
			name:             "Within geofence (strict mode)",
			employeeID:       fixtures.Employee.ID,
			lat:              40.7128,
			lon:              -74.0060,
			isGeofenceStrict: true,
			expectedValid:    true,
			shouldError:      false,
		},
		{
			name:             "Outside geofence (strict mode - should fail)",
			employeeID:       fixtures.Employee.ID,
			lat:              34.0522,
			lon:              -118.2437,
			isGeofenceStrict: true,
			expectedValid:    false,
			shouldError:      true,
		},
		{
			name:             "Outside geofence (non-strict mode - should warn)",
			employeeID:       fixtures.Employee.ID,
			lat:              34.0522,
			lon:              -118.2437,
			isGeofenceStrict: false,
			expectedValid:    true,
			shouldError:      false,
		},
	}

	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			result, err := svc.ValidatePunchLocation(context.Background(), tt.employeeID, companyID, tt.lat, tt.lon, tt.isGeofenceStrict)

			if tt.shouldError {
				assert.Error(t, err)
			} else {
				assert.NoError(t, err)
			}

			assert.Equal(t, tt.expectedValid, result.IsValid)
		})
	}
}

func TestGeofenceService_GetNearestBranch(t *testing.T) {
	db, teardown := testutil.SetupTestDB(t)
	defer teardown()

	branchModel, _ := models.InitBranchModel(db)
	locationModel, _ := models.InitLocationModel(db)
	userModel, _ := models.InitUserModel(db)

	svc := NewGeofenceService(&branchModel, &locationModel, &userModel)

	fixtures, err := testutil.CreateTestFixtures(db)
	assert.NoError(t, err)

	companyID := fixtures.CompanyID

	// Create multiple branches
	hq, _ := branchModel.Create(models.Branch{
		CompanyID:    companyID,
		Name:         "HQ",
		Latitude:     40.7128,
		Longitude:    -74.0060,
		RadiusMeters: 500,
		IsActive:     true,
	})

	remote, _ := branchModel.Create(models.Branch{
		CompanyID:    companyID,
		Name:         "Remote",
		Latitude:     34.0522,
		Longitude:    -118.2437,
		RadiusMeters: 300,
		IsActive:     true,
	})

	// Test from New York area
	branch, distance, err := svc.GetNearestBranch(context.Background(), 40.7128, -74.0060, companyID)

	assert.NoError(t, err)
	assert.Equal(t, hq.ID, branch.ID)
	assert.Less(t, distance, 100.0)

	// Test from LA area
	branch, distance, err = svc.GetNearestBranch(context.Background(), 34.0522, -118.2437, companyID)

	assert.NoError(t, err)
	assert.Equal(t, remote.ID, branch.ID)
	assert.Less(t, distance, 100.0)
}
