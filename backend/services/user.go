package services

import (
	"github.com/employeepro/backend/models"
	"github.com/employeepro/backend/utils"
)

type UserService struct {
	userModel *models.UserModel
}

func NewUserService(userModel *models.UserModel) *UserService {
	return &UserService{userModel: userModel}
}

func (userSvc *UserService) RegisterUser(user models.User) (models.User, error) {
	hashedPassword, err := utils.HashPassword(user.PasswordHash)
	if err != nil {
		return user, err
	}
	user.PasswordHash = hashedPassword

	user, err = userSvc.userModel.InsertUser(user)
	if err != nil {
		return user, err
	}
	return user, nil
}

func (userSvc *UserService) GetUser(userId string) (models.User, error) {
	return userSvc.userModel.GetById(userId)
}

func (userSvc *UserService) Authenticate(email, password string) (models.User, error) {
	user, err := userSvc.userModel.GetByEmail(email)
	if err != nil {
		return user, err
	}

	err = utils.VerifyPassword(user.PasswordHash, password)
	if err != nil {
		return user, err
	}
	return user, nil
}
