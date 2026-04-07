package services_test

import (
	"testing"
	"time"

	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"

	"github.com/employeepro/backend/models"
	"github.com/employeepro/backend/services"
	"github.com/employeepro/backend/testutil"
)

func TestPasswordResetService_RequestReset(t *testing.T) {
	db, cleanup := testutil.SetupTestDB(t)
	defer cleanup()

	fixtures, err := testutil.CreateTestFixtures(db)
	require.NoError(t, err)

	resetModel, err := models.InitPasswordResetModel(db)
	require.NoError(t, err)
	userModel, err := models.InitUserModel(db)
	require.NoError(t, err)

	svc := services.NewPasswordResetService(&resetModel, &userModel)

	token, err := svc.RequestReset(fixtures.Owner.Email)
	require.NoError(t, err)
	assert.NotEmpty(t, token)
	assert.Len(t, token, 64)
}

func TestPasswordResetService_RequestReset_UserNotFound(t *testing.T) {
	db, cleanup := testutil.SetupTestDB(t)
	defer cleanup()

	resetModel, err := models.InitPasswordResetModel(db)
	require.NoError(t, err)
	userModel, err := models.InitUserModel(db)
	require.NoError(t, err)

	svc := services.NewPasswordResetService(&resetModel, &userModel)

	token, err := svc.RequestReset("nonexistent@test.com")
	require.NoError(t, err)
	assert.Empty(t, token)
}

func TestPasswordResetService_ResetPassword(t *testing.T) {
	db, cleanup := testutil.SetupTestDB(t)
	defer cleanup()

	fixtures, err := testutil.CreateTestFixtures(db)
	require.NoError(t, err)

	resetModel, err := models.InitPasswordResetModel(db)
	require.NoError(t, err)
	userModel, err := models.InitUserModel(db)
	require.NoError(t, err)

	svc := services.NewPasswordResetService(&resetModel, &userModel)

	token, err := svc.RequestReset(fixtures.Owner.Email)
	require.NoError(t, err)

	err = svc.ResetPassword(token, "newSecurePassword123")
	require.NoError(t, err)

	user, err := userModel.GetByEmail(fixtures.Owner.Email)
	require.NoError(t, err)
	assert.NotEmpty(t, user.PasswordHash)
	assert.NotEqual(t, "hashedpassword", user.PasswordHash)
}

func TestPasswordResetService_ResetPassword_InvalidToken(t *testing.T) {
	db, cleanup := testutil.SetupTestDB(t)
	defer cleanup()

	resetModel, err := models.InitPasswordResetModel(db)
	require.NoError(t, err)
	userModel, err := models.InitUserModel(db)
	require.NoError(t, err)

	svc := services.NewPasswordResetService(&resetModel, &userModel)

	err = svc.ResetPassword("invalid-token", "newPassword123")
	assert.Error(t, err)
	assert.Contains(t, err.Error(), "invalid or expired reset token")
}

func TestPasswordResetService_ResetPassword_UsedToken(t *testing.T) {
	db, cleanup := testutil.SetupTestDB(t)
	defer cleanup()

	fixtures, err := testutil.CreateTestFixtures(db)
	require.NoError(t, err)

	resetModel, err := models.InitPasswordResetModel(db)
	require.NoError(t, err)
	userModel, err := models.InitUserModel(db)
	require.NoError(t, err)

	svc := services.NewPasswordResetService(&resetModel, &userModel)

	token, err := svc.RequestReset(fixtures.Owner.Email)
	require.NoError(t, err)

	err = svc.ResetPassword(token, "firstPassword123")
	require.NoError(t, err)

	err = svc.ResetPassword(token, "secondPassword123")
	assert.Error(t, err)
	assert.Contains(t, err.Error(), "invalid or expired reset token")
}

func TestPasswordResetModel_DeleteExpired(t *testing.T) {
	db, cleanup := testutil.SetupTestDB(t)
	defer cleanup()

	fixtures, err := testutil.CreateTestFixtures(db)
	require.NoError(t, err)

	resetModel, err := models.InitPasswordResetModel(db)
	require.NoError(t, err)

	expiredReset := models.PasswordReset{
		UserID:    fixtures.Owner.ID,
		Token:     "expired-token",
		ExpiresAt: time.Now().Add(-1 * time.Hour).Format("2006-01-02 15:04:05"),
	}
	err = resetModel.CreateReset(expiredReset)
	require.NoError(t, err)

	validReset := models.PasswordReset{
		UserID:    fixtures.Owner.ID,
		Token:     "valid-token",
		ExpiresAt: time.Now().Add(1 * time.Hour).Format("2006-01-02 15:04:05"),
	}
	err = resetModel.CreateReset(validReset)
	require.NoError(t, err)

	err = resetModel.DeleteExpired()
	require.NoError(t, err)

	_, err = resetModel.GetByToken("expired-token")
	assert.Error(t, err)

	_, err = resetModel.GetByToken("valid-token")
	require.NoError(t, err)
}
