package services_test

import (
	"testing"

	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"

	"github.com/employeepro/backend/models"
	"github.com/employeepro/backend/services"
	"github.com/employeepro/backend/testutil"
)

func TestEmailService_QueueEmail(t *testing.T) {
	db, cleanup := testutil.SetupTestDB(t)
	defer cleanup()

	_, err := testutil.CreateTestFixtures(db)
	require.NoError(t, err)

	emailModel, err := models.InitEmailQueueModel(db)
	require.NoError(t, err)

	svc := services.NewEmailService(&emailModel, services.EmailConfig{
		SMTPHost: "smtp.test.com",
		SMTPPort: 587,
	})

	email := models.EmailQueue{
		ToEmail:   "test@example.com",
		Subject:   "Test Email",
		Body:      "This is a test email body",
		FromEmail: "noreply@employeepro.com",
		Status:    "pending",
	}

	err = svc.QueueEmail(email)
	require.NoError(t, err)

	emails, err := emailModel.GetPending(10)
	require.NoError(t, err)
	assert.Greater(t, len(emails), 0)
}

func TestEmailService_ValidateEmailConfig_MissingHost(t *testing.T) {
	emailModel := &models.EmailQueueModel{}
	svc := services.NewEmailService(emailModel, services.EmailConfig{
		SMTPHost:  "",
		SMTPPort:  587,
		FromEmail: "test@example.com",
	})

	err := svc.ValidateEmailConfig()

	assert.Error(t, err)
	assert.Contains(t, err.Error(), "SMTP host")
}

func TestEmailService_ValidateEmailConfig_MissingPort(t *testing.T) {
	emailModel := &models.EmailQueueModel{}
	svc := services.NewEmailService(emailModel, services.EmailConfig{
		SMTPHost:  "smtp.test.com",
		SMTPPort:  0,
		FromEmail: "test@example.com",
	})

	err := svc.ValidateEmailConfig()

	assert.Error(t, err)
	assert.Contains(t, err.Error(), "SMTP port")
}

func TestEmailService_ValidateEmailConfig_MissingFromEmail(t *testing.T) {
	emailModel := &models.EmailQueueModel{}
	svc := services.NewEmailService(emailModel, services.EmailConfig{
		SMTPHost:  "smtp.test.com",
		SMTPPort:  587,
		FromEmail: "",
	})

	err := svc.ValidateEmailConfig()

	assert.Error(t, err)
	assert.Contains(t, err.Error(), "From email")
}

func TestEmailService_ValidateEmailConfig_Success(t *testing.T) {
	emailModel := &models.EmailQueueModel{}
	svc := services.NewEmailService(emailModel, services.EmailConfig{
		SMTPHost:  "smtp.test.com",
		SMTPPort:  587,
		FromEmail: "test@example.com",
	})

	err := svc.ValidateEmailConfig()

	assert.NoError(t, err)
}

func TestParseEmailList_Valid(t *testing.T) {
	emails := "test1@example.com,test2@example.com,test3@example.com"

	result := services.ParseEmailList(emails)

	assert.Len(t, result, 3)
	assert.Equal(t, "test1@example.com", result[0])
	assert.Equal(t, "test2@example.com", result[1])
	assert.Equal(t, "test3@example.com", result[2])
}

func TestParseEmailList_Empty(t *testing.T) {
	emails := ""

	result := services.ParseEmailList(emails)

	assert.Nil(t, result)
}

func TestParseEmailList_Whitespace(t *testing.T) {
	emails := "   "

	result := services.ParseEmailList(emails)

	assert.Nil(t, result)
}
