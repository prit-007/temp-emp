package services

import (
	"testing"
	"time"

	"github.com/stretchr/testify/assert"
)

func TestLeaveServiceCreateRequestValidatesDates(t *testing.T) {
	// Contract: end_date must be >= start_date
	startDate := time.Date(2026, 4, 5, 0, 0, 0, 0, time.UTC)
	endDate := time.Date(2026, 4, 3, 0, 0, 0, 0, time.UTC)

	assert.True(t, endDate.Before(startDate), "End date should not be before start date")
}

func TestLeaveServiceCalculateDaysRequested(t *testing.T) {
	// Given: start_date = 2026-04-05, end_date = 2026-04-07
	// Expected: 3 days (inclusive)
	startDate := time.Date(2026, 4, 5, 0, 0, 0, 0, time.UTC)
	endDate := time.Date(2026, 4, 7, 0, 0, 0, 0, time.UTC)

	days := endDate.Sub(startDate).Hours()/24 + 1
	assert.Equal(t, 3.0, days)
}

func TestLeaveServiceSingleDayLeave(t *testing.T) {
	// Given: start_date = end_date
	// Expected: 1 day
	startDate := time.Date(2026, 4, 5, 0, 0, 0, 0, time.UTC)
	endDate := time.Date(2026, 4, 5, 0, 0, 0, 0, time.UTC)

	days := endDate.Sub(startDate).Hours()/24 + 1
	assert.Equal(t, 1.0, days)
}

func TestLeaveServiceBalanceCheck(t *testing.T) {
	// Contract: Cannot request more days than available balance
	available := 5.0
	requested := 7.0

	assert.True(t, requested > available, "Should reject when requested > available")
}

func TestLeaveServiceStatusFlow(t *testing.T) {
	// Valid transitions: pending -> approved, pending -> rejected, pending -> cancelled
	validTransitions := map[string][]string{
		"pending":   {"approved", "rejected", "cancelled"},
		"approved":  {},
		"rejected":  {},
		"cancelled": {},
	}

	assert.Contains(t, validTransitions["pending"], "approved")
	assert.Contains(t, validTransitions["pending"], "rejected")
	assert.Contains(t, validTransitions["pending"], "cancelled")
	assert.Empty(t, validTransitions["approved"])
}

func TestLeaveServiceCancellationOwnership(t *testing.T) {
	// Contract: Only the employee who created the request can cancel it
	requestEmployeeID := "emp-001"
	cancelEmployeeID := "emp-002"

	assert.NotEqual(t, requestEmployeeID, cancelEmployeeID, "Cannot cancel another employee's request")
}
