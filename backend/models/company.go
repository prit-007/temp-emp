package models

import (
	"database/sql"
	"time"

	"github.com/doug-martin/goqu/v9"
	"github.com/rs/xid"
)

const CompanyTable = "companies"
const CompanyMemberTable = "company_members"

type Company struct {
	ID          string `json:"id"`
	Name        string `json:"name" db:"name" validate:"required"`
	Slug        string `json:"slug" db:"slug" validate:"required"`
	Description string `json:"description,omitempty" db:"description"`
	OwnerID     string `json:"owner_id" db:"owner_id"`
	Status      string `json:"status" db:"status"`
	Settings    string `json:"settings,omitempty" db:"settings"`
	CreatedAt   string `json:"created_at,omitempty" db:"created_at"`
	UpdatedAt   string `json:"updated_at,omitempty" db:"updated_at"`
}

type CompanyMember struct {
	ID         string  `json:"id"`
	CompanyID  string  `json:"company_id" db:"company_id"`
	EmployeeID string  `json:"employee_id" db:"employee_id"`
	Role       string  `json:"role" db:"role"`
	Status     string  `json:"status" db:"status"`
	JoinedAt   string  `json:"joined_at,omitempty" db:"joined_at"`
	LeftAt     *string `json:"left_at,omitempty" db:"left_at"`
}

type CompanyWithMemberRole struct {
	Company
	MemberRole string `json:"member_role" db:"role"`
}

type CompanyModel struct {
	db *goqu.Database
}

func InitCompanyModel(goqu *goqu.Database) (CompanyModel, error) {
	return CompanyModel{db: goqu}, nil
}

func (model *CompanyModel) CreateCompany(company Company) (Company, error) {
	company.ID = xid.New().String()
	company.Status = "active"
	_, err := model.db.Insert(CompanyTable).Rows(goqu.Record{
		"id":          company.ID,
		"name":        company.Name,
		"slug":        company.Slug,
		"description": company.Description,
		"owner_id":    company.OwnerID,
		"status":      company.Status,
		"settings":    company.Settings,
	}).Executor().Exec()
	if err != nil {
		return company, err
	}
	return model.GetByID(company.ID)
}

func (model *CompanyModel) GetByID(id string) (Company, error) {
	company := Company{}
	found, err := model.db.From(CompanyTable).Where(goqu.Ex{"id": id, "status": "active"}).ScanStruct(&company)
	if err != nil {
		return company, err
	}
	if !found {
		return company, sql.ErrNoRows
	}
	return company, nil
}

func (model *CompanyModel) GetBySlug(slug string) (Company, error) {
	company := Company{}
	found, err := model.db.From(CompanyTable).Where(goqu.Ex{"slug": slug, "status": "active"}).ScanStruct(&company)
	if err != nil {
		return company, err
	}
	if !found {
		return company, sql.ErrNoRows
	}
	return company, nil
}

func (model *CompanyModel) GetCompaniesByOwnerID(ownerID string) ([]Company, error) {
	var companies []Company
	err := model.db.From(CompanyTable).Where(goqu.Ex{"owner_id": ownerID, "status": "active"}).Order(goqu.I("created_at").Desc()).ScanStructs(&companies)
	if err != nil {
		return companies, err
	}
	return companies, nil
}

func (model *CompanyModel) GetCompaniesByEmployeeID(employeeID string) ([]CompanyWithMemberRole, error) {
	var companies []CompanyWithMemberRole
	err := model.db.From(CompanyTable).
		Select(
			goqu.T(CompanyTable).Col("id"),
			goqu.T(CompanyTable).Col("name"),
			goqu.T(CompanyTable).Col("slug"),
			goqu.T(CompanyTable).Col("description"),
			goqu.T(CompanyTable).Col("owner_id"),
			goqu.T(CompanyTable).Col("status"),
			goqu.T(CompanyTable).Col("settings"),
			goqu.T(CompanyTable).Col("created_at"),
			goqu.T(CompanyTable).Col("updated_at"),
			goqu.T(CompanyMemberTable).Col("role"),
		).
		LeftJoin(goqu.T(CompanyMemberTable), goqu.On(
			goqu.T(CompanyTable).Col("id").Eq(goqu.T(CompanyMemberTable).Col("company_id")),
		)).
		Where(
			goqu.T(CompanyMemberTable).Col("employee_id").Eq(employeeID),
			goqu.T(CompanyMemberTable).Col("status").Eq("active"),
			goqu.T(CompanyTable).Col("status").Eq("active"),
		).
		Order(goqu.T(CompanyMemberTable).Col("joined_at").Desc()).
		ScanStructs(&companies)
	if err != nil {
		return companies, err
	}
	return companies, nil
}

func (model *CompanyModel) SlugExists(slug string) (bool, error) {
	count, err := model.db.From(CompanyTable).Where(goqu.Ex{"slug": slug}).Count()
	if err != nil {
		return false, err
	}
	return count > 0, nil
}

func (model *CompanyModel) AddMember(member CompanyMember) error {
	member.ID = xid.New().String()
	member.Status = "active"
	_, err := model.db.Insert(CompanyMemberTable).Rows(goqu.Record{
		"id":          member.ID,
		"company_id":  member.CompanyID,
		"employee_id": member.EmployeeID,
		"role":        member.Role,
		"status":      member.Status,
	}).Executor().Exec()
	return err
}

func (model *CompanyModel) GetMember(companyID, employeeID string) (CompanyMember, error) {
	member := CompanyMember{}
	found, err := model.db.From(CompanyMemberTable).Where(goqu.Ex{
		"company_id":  companyID,
		"employee_id": employeeID,
		"status":      "active",
	}).ScanStruct(&member)
	if err != nil {
		return member, err
	}
	if !found {
		return member, sql.ErrNoRows
	}
	return member, nil
}

func (model *CompanyModel) GetMembersByCompany(companyID string) ([]CompanyMember, error) {
	var members []CompanyMember
	err := model.db.From(CompanyMemberTable).Where(goqu.Ex{
		"company_id": companyID,
		"status":     "active",
	}).ScanStructs(&members)
	if err != nil {
		return members, err
	}
	return members, nil
}

func (model *CompanyModel) RemoveMember(companyID, employeeID string) error {
	_, err := model.db.Update(CompanyMemberTable).Set(goqu.Record{
		"status":  "left",
		"left_at": time.Now(),
	}).Where(goqu.Ex{
		"company_id":  companyID,
		"employee_id": employeeID,
		"status":      "active",
	}).Executor().Exec()
	return err
}

func (model *CompanyModel) UpdateMemberRole(companyID, employeeID, role string) error {
	_, err := model.db.Update(CompanyMemberTable).Set(goqu.Record{
		"role": role,
	}).Where(goqu.Ex{
		"company_id":  companyID,
		"employee_id": employeeID,
		"status":      "active",
	}).Executor().Exec()
	return err
}
