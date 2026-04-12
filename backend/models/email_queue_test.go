package models_test

import (
	"testing"

	"github.com/employeepro/backend/models"
	"github.com/employeepro/backend/testutil"
	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
)

func TestEmailQueueModel_Create(t *testing.T) {
	db, cleanup := testutil.SetupTestDB(t)
	defer cleanup()

	_, err := testutil.CreateTestFixtures(db)
	require.NoError(t, err)

	emailModel, err := models.InitEmailQueueModel(db)
	require.NoError(t, err)

	email := models.EmailQueue{
		ToEmail:   "test@example.com",
		Subject:   "Test Email",
		Body:      "Test body",
		FromEmail: "noreply@employeepro.com",
		Status:    "pending",
	}

	err = emailModel.Create(email)
	require.NoError(t, err)
}

func TestEmailQueueModel_GetPending(t *testing.T) {
	db, cleanup := testutil.SetupTestDB(t)
	defer cleanup()

	_, err := testutil.CreateTestFixtures(db)
	require.NoError(t, err)

	emailModel, err := models.InitEmailQueueModel(db)
	require.NoError(t, err)

	email := models.EmailQueue{
		ToEmail:   "test@example.com",
		Subject:   "Test Email",
		Body:      "Test body",
		FromEmail: "noreply@employeepro.com",
		Status:    "pending",
	}
	err = emailModel.Create(email)
	require.NoError(t, err)

	emails, err := emailModel.GetPending(10)
	require.NoError(t, err)
	assert.GreaterOrEqual(t, len(emails), 1)
}

func TestEmailQueueModel_MarkSent(t *testing.T) {
	db, cleanup := testutil.SetupTestDB(t)
	defer cleanup()

	_, err := testutil.CreateTestFixtures(db)
	require.NoError(t, err)

	emailModel, err := models.InitEmailQueueModel(db)
	require.NoError(t, err)

	email := models.EmailQueue{
		ToEmail:   "test@example.com",
		Subject:   "Test Email",
		Body:      "Test body",
		FromEmail: "noreply@employeepro.com",
		Status:    "pending",
	}
	err = emailModel.Create(email)
	require.NoError(t, err)

	emails, err := emailModel.GetPending(10)
	require.NoError(t, err)
	require.GreaterOrEqual(t, len(emails), 1)

	err = emailModel.MarkSent(emails[0].ID)
	require.NoError(t, err)

	updated, err := emailModel.GetByID(emails[0].ID)
	require.NoError(t, err)
	assert.Equal(t, "sent", updated.Status)
	assert.NotEmpty(t, updated.SentAt)
}

func TestEmailQueueModel_MarkFailed(t *testing.T) {
	db, cleanup := testutil.SetupTestDB(t)
	defer cleanup()

	_, err := testutil.CreateTestFixtures(db)
	require.NoError(t, err)

	emailModel, err := models.InitEmailQueueModel(db)
	require.NoError(t, err)

	email := models.EmailQueue{
		ToEmail:   "test@example.com",
		Subject:   "Test Email",
		Body:      "Test body",
		FromEmail: "noreply@employeepro.com",
		Status:    "pending",
	}
	err = emailModel.Create(email)
	require.NoError(t, err)

	emails, err := emailModel.GetPending(10)
	require.NoError(t, err)
	require.GreaterOrEqual(t, len(emails), 1)

	err = emailModel.MarkFailed(emails[0].ID, "SMTP connection failed")
	require.NoError(t, err)

	updated, err := emailModel.GetByID(emails[0].ID)
	require.NoError(t, err)
	assert.Equal(t, "failed", updated.Status)
	assert.Equal(t, 1, updated.Attempts)
	assert.NotEmpty(t, updated.ErrorMessage)
}

func TestEmailQueueModel_GetByID(t *testing.T) {
	db, cleanup := testutil.SetupTestDB(t)
	defer cleanup()

	_, err := testutil.CreateTestFixtures(db)
	require.NoError(t, err)

	emailModel, err := models.InitEmailQueueModel(db)
	require.NoError(t, err)

	email := models.EmailQueue{
		ToEmail:   "test@example.com",
		Subject:   "Test Email",
		Body:      "Test body",
		FromEmail: "noreply@employeepro.com",
		Status:    "pending",
	}
	err = emailModel.Create(email)
	require.NoError(t, err)

	emails, err := emailModel.GetPending(10)
	require.NoError(t, err)
	require.GreaterOrEqual(t, len(emails), 1)

	fetched, err := emailModel.GetByID(emails[0].ID)
	require.NoError(t, err)
	assert.Equal(t, "test@example.com", fetched.ToEmail)
	assert.Equal(t, "Test Email", fetched.Subject)
}
