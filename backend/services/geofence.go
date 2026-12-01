package services

import (
	"context"
	"errors"
	"fmt"
	"math"
	"strings"
	"time"

	"github.com/employeepro/backend/models"
)

type GeofenceService struct {
	branchModel   *models.BranchModel
	locationModel *models.LocationModel
	userModel     *models.UserModel
	leaveModel    *models.LeaveModel
}

func NewGeofenceService(branchModel *models.BranchModel, locationModel *models.LocationModel, userModel *models.UserModel) *GeofenceService {
	return &GeofenceService{
		branchModel:   branchModel,
		locationModel: locationModel,
		userModel:     userModel,
	}
}

func NewGeofenceServiceWithLeave(branchModel *models.BranchModel, locationModel *models.LocationModel, userModel *models.UserModel, leaveModel *models.LeaveModel) *GeofenceService {
	return &GeofenceService{
		branchModel:   branchModel,
		locationModel: locationModel,
		userModel:     userModel,
		leaveModel:    leaveModel,
	}
}

// DistanceMeters calculates the distance between two GPS coordinates in meters using Haversine formula
func (svc *GeofenceService) DistanceMeters(lat1, lon1, lat2, lon2 float64) float64 {
	const earthRadiusMeters = 6371000.0

	lat1Rad := lat1 * math.Pi / 180.0
	lat2Rad := lat2 * math.Pi / 180.0
	deltaLat := (lat2 - lat1) * math.Pi / 180.0
	deltaLon := (lon2 - lon1) * math.Pi / 180.0

	a := math.Sin(deltaLat/2)*math.Sin(deltaLat/2) +
		math.Cos(lat1Rad)*math.Cos(lat2Rad)*
			math.Sin(deltaLon/2)*math.Sin(deltaLon/2)
	c := 2 * math.Asin(math.Sqrt(a))

	return earthRadiusMeters * c
}

// IsWithinGeofence checks if coordinates are within a geofence radius
func (svc *GeofenceService) IsWithinGeofence(lat, lon float64, branch models.Branch) bool {
	distance := svc.DistanceMeters(lat, lon, branch.Latitude, branch.Longitude)
	return distance <= branch.RadiusMeters
}

// ValidatePunchLocation validates punch in/out against geofence rules
func (svc *GeofenceService) ValidatePunchLocation(ctx context.Context, employeeID, companyID string, lat, lon float64, isGeofenceStrict bool) (GeofenceValidationResult, error) {
	result := GeofenceValidationResult{
		IsValid:    false,
		Distance:   0,
		BranchName: "",
		Message:    "",
	}

	// Get employee's assigned branch
	employee, err := svc.userModel.GetByIDAndCompany(employeeID, companyID)
	if err != nil {
		return result, fmt.Errorf("employee not found: %w", err)
	}

	if employee.BranchID == nil || *employee.BranchID == "" {
		return result, errors.New("employee has no assigned branch")
	}

	// Get branch geofence details
	branch, err := svc.branchModel.GetByID(*employee.BranchID)
	if err != nil {
		return result, fmt.Errorf("branch not found: %w", err)
	}

	distance := svc.DistanceMeters(lat, lon, branch.Latitude, branch.Longitude)
	result.Distance = distance
	result.BranchName = branch.Name

	// Check if within geofence
	isWithin := svc.IsWithinGeofence(lat, lon, branch)

	if isWithin {
		result.IsValid = true
		result.Message = fmt.Sprintf("Within geofence (%d m)", int(distance))
		return result, nil
	}

	// Outside geofence - check strictness setting
	result.Message = fmt.Sprintf("Outside geofence by %d m", int(distance))

	if isGeofenceStrict {
		result.IsValid = false
		return result, fmt.Errorf("geofence violation: %s", result.Message)
	}

	// If not strict, warn but allow
	result.IsValid = true
	result.WarningLevel = "warning"
	return result, nil
}

// GetNearestBranch finds the closest branch to coordinates
func (svc *GeofenceService) GetNearestBranch(ctx context.Context, lat, lon float64, companyID string) (models.Branch, float64, error) {
	branches, err := svc.branchModel.GetByCompany(companyID)
	if err != nil {
		return models.Branch{}, 0, err
	}

	if len(branches) == 0 {
		return models.Branch{}, 0, errors.New("no branches found for company")
	}

	var nearestBranch models.Branch
	minDistance := math.MaxFloat64

	for i := range branches {
		distance := svc.DistanceMeters(lat, lon, branches[i].Latitude, branches[i].Longitude)
		if distance < minDistance {
			minDistance = distance
			nearestBranch = branches[i]
		}
	}

	return nearestBranch, minDistance, nil
}

// CanWorkFromHome checks if employee is on work-from-home leave
func (svc *GeofenceService) CanWorkFromHome(ctx context.Context, employeeID, companyID string) bool {
	if svc.leaveModel == nil {
		return false
	}

	today := time.Now().Format("2006-01-02")
	leaves, err := svc.leaveModel.GetActiveLeaveRequestsForEmployee(ctx, employeeID, companyID, today)
	if err != nil {
		return false
	}

	for i := range leaves {
		lt, _ := svc.leaveModel.GetLeaveTypeByID(leaves[i].LeaveTypeID, companyID)
		if isWFHLeaveType(lt.Name) {
			return true
		}
	}
	return false
}

func isWFHLeaveType(name string) bool {
	lowerName := strings.ToLower(name)
	wfhTypes := []string{"work from home", "wfh", "remote", "work from home", "work-from-home", "telecommute"}
	for _, t := range wfhTypes {
		if strings.Contains(lowerName, t) {
			return true
		}
	}
	return false
}

type GeofenceValidationResult struct {
	IsValid      bool
	Distance     float64
	BranchName   string
	WarningLevel string // "warning" or ""
	Message      string
}
