package models

import (
	"database/sql"

	"github.com/doug-martin/goqu/v9"
	"github.com/rs/xid"
)

const UserTable = "employees"

type User struct {
	ID           string  `json:"id"`
	Name         string  `json:"name" db:"name" validate:"required"`
	Email        string  `json:"email" db:"email" validate:"required"`
	Phone        *string `json:"phone,omitempty" db:"phone"`
	PasswordHash string  `json:"-" db:"password_hash" validate:"required"`
	DepartmentID *string `json:"department_id,omitempty" db:"department_id"`
	BranchID     *string `json:"branch_id,omitempty" db:"branch_id"`
	ShiftID      *string `json:"shift_id,omitempty" db:"shift_id"`
	Role         string  `json:"role" db:"role"`
	JoiningDate  string  `json:"joining_date" db:"joining_date"`
	ManagerID    *string `json:"manager_id,omitempty" db:"manager_id"`
	Status       string  `json:"status" db:"status"`
	CreatedAt    string  `json:"created_at,omitempty" db:"created_at"`
}

type UserModel struct {
	db *goqu.Database
}

func InitUserModel(goqu *goqu.Database) (UserModel, error) {
	return UserModel{db: goqu}, nil
}

func (model *UserModel) GetById(id string) (User, error) {
	user := User{}
	found, err := model.db.From(UserTable).Where(goqu.Ex{"id": id}).ScanStruct(&user)
	if err != nil {
		return user, err
	}
	if !found {
		return user, sql.ErrNoRows
	}
	return user, nil
}

func (model *UserModel) GetByEmail(email string) (User, error) {
	user := User{}
	found, err := model.db.From(UserTable).Where(goqu.Ex{"email": email}).ScanStruct(&user)
	if err != nil {
		return user, err
	}
	if !found {
		return user, sql.ErrNoRows
	}
	return user, nil
}

func (model *UserModel) InsertUser(user User) (User, error) {
	user.ID = xid.New().String()
	user.Status = "active"
	_, err := model.db.Insert(UserTable).Rows(goqu.Record{
		"id":            user.ID,
		"name":          user.Name,
		"email":         user.Email,
		"phone":         user.Phone,
		"password_hash": user.PasswordHash,
		"department_id": user.DepartmentID,
		"branch_id":     user.BranchID,
		"shift_id":      user.ShiftID,
		"role":          user.Role,
		"joining_date":  user.JoiningDate,
		"manager_id":    user.ManagerID,
		"status":        user.Status,
	}).Executor().Exec()
	if err != nil {
		return user, err
	}
	return model.GetById(user.ID)
}

func (model *UserModel) CountUsers() (int64, error) {
	return model.db.From(UserTable).Count()
}

func (model *UserModel) GetByIDAndCompany(id, companyID string) (User, error) {
	// For now, just get the employee by ID since company_id is already in employees table
	user, err := model.GetById(id)
	if err != nil {
		return user, err
	}
	// In future, validate company membership here
	return user, nil
}

func (model *UserModel) UpdatePassword(userID, hashedPassword string) (User, error) {
	_, err := model.db.Update(UserTable).Set(goqu.Record{
		"password_hash": hashedPassword,
	}).Where(goqu.Ex{"id": userID}).Executor().Exec()
	if err != nil {
		return User{}, err
	}
	return model.GetById(userID)
}
