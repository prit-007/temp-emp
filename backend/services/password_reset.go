package services

import (
	"crypto/rand"
	"database/sql"
	"encoding/hex"
	"errors"
	"time"

	"github.com/employeepro/backend/models"
	apperr "github.com/employeepro/backend/pkg/errors"
	"github.com/employeepro/backend/utils"
)

type PasswordResetService struct {
	resetModel *models.PasswordResetModel
	userModel  *models.UserModel
}

func NewPasswordResetService(resetModel *models.PasswordResetModel, userModel *models.UserModel) *PasswordResetService {
	return &PasswordResetService{
		resetModel: resetModel,
		userModel:  userModel,
	}
}

func (svc *PasswordResetService) RequestReset(email string) (string, error) {
	user, err := svc.userModel.GetByEmail(email)
	if err != nil {
		if errors.Is(err, sql.ErrNoRows) {
			return "", nil
		}
		return "", apperr.InternalWrap(err, "error fetching user")
	}

	tokenBytes := make([]byte, 32)
	_, err = rand.Read(tokenBytes)
	if err != nil {
		return "", apperr.InternalWrap(err, "error generating token")
	}
	token := hex.EncodeToString(tokenBytes)

	reset := models.PasswordReset{
		UserID:    user.ID,
		Token:     token,
		ExpiresAt: time.Now().Add(1 * time.Hour).Format("2006-01-02 15:04:05"),
	}

	err = svc.resetModel.CreateReset(reset)
	if err != nil {
		return "", apperr.InternalWrap(err, "error creating reset token")
	}

	return token, nil
}

func (svc *PasswordResetService) ResetPassword(token, newPassword string) error {
	reset, err := svc.resetModel.GetByToken(token)
	if err != nil {
		if errors.Is(err, sql.ErrNoRows) {
			return apperr.BadRequest("invalid or expired reset token")
		}
		return apperr.InternalWrap(err, "error fetching reset token")
	}

	hashedPassword, err := utils.HashPassword(newPassword)
	if err != nil {
		return apperr.InternalWrap(err, "error hashing password")
	}

	_, err = svc.userModel.UpdatePassword(reset.UserID, hashedPassword)
	if err != nil {
		return apperr.InternalWrap(err, "error updating password")
	}

	err = svc.resetModel.MarkUsed(reset.Token)
	if err != nil {
		return apperr.InternalWrap(err, "error marking token as used")
	}

	return nil
}
