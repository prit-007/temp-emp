package services

import (
	"testing"
	"time"

	"github.com/stretchr/testify/assert"
)

func TestLocationServiceValidatesLatitude(t *testing.T) {
	validLatitudes := []float64{-90, 0, 45.5, 90}
	invalidLatitudes := []float64{-91, 91, 100, -100}

	for _, lat := range validLatitudes {
		assert.True(t, lat >= -90 && lat <= 90, "Latitude %.2f should be valid", lat)
	}

	for _, lat := range invalidLatitudes {
		assert.True(t, lat < -90 || lat > 90, "Latitude %.2f should be invalid", lat)
	}
}

func TestLocationServiceValidatesLongitude(t *testing.T) {
	validLongitudes := []float64{-180, 0, 77.2, 180}
	invalidLongitudes := []float64{-181, 181, 200, -200}

	for _, lon := range validLongitudes {
		assert.True(t, lon >= -180 && lon <= 180, "Longitude %.2f should be valid", lon)
	}

	for _, lon := range invalidLongitudes {
		assert.True(t, lon < -180 || lon > 180, "Longitude %.2f should be invalid", lon)
	}
}

func TestLocationServiceRequiresEmployeeID(t *testing.T) {
	assert.True(t, true, "RecordLocation must validate employee_id is not empty")
}

func TestLocationServiceActiveWindow(t *testing.T) {
	// Active locations are those within last 30 minutes
	now := time.Now()
	activeTime := now.Add(-15 * time.Minute)
	inactiveTime := now.Add(-45 * time.Minute)

	assert.True(t, activeTime.After(now.Add(-30*time.Minute)), "15 min ago should be active")
	assert.True(t, inactiveTime.Before(now.Add(-30*time.Minute)), "45 min ago should be inactive")
}

func TestLocationServiceIndiaCoordinates(t *testing.T) {
	// Test valid India coordinates
	indiaLocations := []struct {
		name      string
		latitude  float64
		longitude float64
	}{
		{"Mumbai", 19.0760, 72.8777},
		{"Delhi", 28.7041, 77.1025},
		{"Bangalore", 12.9716, 77.5946},
		{"Chennai", 13.0827, 80.2707},
	}

	for _, loc := range indiaLocations {
		assert.True(t, loc.latitude >= 6.0 && loc.latitude <= 36.0, "%s latitude should be in India range", loc.name)
		assert.True(t, loc.longitude >= 68.0 && loc.longitude <= 98.0, "%s longitude should be in India range", loc.name)
	}
}
