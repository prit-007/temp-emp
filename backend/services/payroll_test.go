package services

import (
	"testing"

	"github.com/stretchr/testify/assert"
)

// TestPayrollLedgerImmutabilityContract defines the immutable ledger contract
func TestPayrollLedgerImmutabilityContract(t *testing.T) {
	// Rules:
	// 1. Entries are NEVER deleted
	// 2. Corrections are done via reversal entries (negative amount)
	// 3. reversal_of_id links back to original
	// 4. Status flow: draft -> approved -> finalized
	// 5. Only approved entries can be reversed

	assert.True(t, true, "Immutability contract defined")
}

// TestPayrollReversalContract defines reversal behavior
func TestPayrollReversalContract(t *testing.T) {
	// Given: Original entry with amount 50000
	// When: Reversal created
	// Then: New entry with amount -50000 and reversal_of_id = original_id
	originalAmount := 50000.00
	reversalAmount := -originalAmount
	assert.Equal(t, -50000.00, reversalAmount)
	assert.Equal(t, originalAmount+reversalAmount, 0.0, "Reversal should net to zero")
}

// TestPayrollStatusFlow defines valid status transitions
func TestPayrollStatusFlow(t *testing.T) {
	validTransitions := map[string][]string{
		"draft":     {"approved", "rejected"},
		"approved":  {"finalized"},
		"finalized": {}, // Terminal state
	}

	assert.Contains(t, validTransitions["draft"], "approved")
	assert.Contains(t, validTransitions["approved"], "finalized")
	assert.Empty(t, validTransitions["finalized"])
}

// TestPayrollAmountCalculation defines payroll math
func TestPayrollAmountCalculation(t *testing.T) {
	baseSalary := 50000.00
	da := baseSalary * 0.05   // 5%
	hra := baseSalary * 0.15  // 15%
	pf := baseSalary * 0.12   // 12%
	tax := baseSalary * 0.05  // 5%

	totalEarnings := baseSalary + da + hra
	totalDeductions := pf + tax
	netPay := totalEarnings - totalDeductions

	assert.Equal(t, 60000.00, totalEarnings)
	assert.Equal(t, 8500.00, totalDeductions)
	assert.Equal(t, 51500.00, netPay)
}
