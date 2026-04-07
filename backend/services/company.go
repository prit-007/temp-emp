package services

import (
	"database/sql"
	"errors"

	"github.com/employeepro/backend/models"
	apperr "github.com/employeepro/backend/pkg/errors"
)

type CompanyService struct {
	companyModel *models.CompanyModel
	userModel    *models.UserModel
}

func NewCompanyService(companyModel *models.CompanyModel, userModel *models.UserModel) *CompanyService {
	return &CompanyService{
		companyModel: companyModel,
		userModel:    userModel,
	}
}

func (svc *CompanyService) GetUserModel() *models.UserModel {
	return svc.userModel
}

func (svc *CompanyService) CreateCompany(name, slug, description, ownerEmail string) (models.Company, error) {
	owner, err := svc.userModel.GetByEmail(ownerEmail)
	if err != nil {
		if errors.Is(err, sql.ErrNoRows) {
			return models.Company{}, apperr.NotFound("user not found")
		}
		return models.Company{}, apperr.InternalWrap(err, "error fetching user")
	}

	exists, err := svc.companyModel.SlugExists(slug)
	if err != nil {
		return models.Company{}, apperr.InternalWrap(err, "error checking slug")
	}
	if exists {
		return models.Company{}, apperr.CompanySlugExists()
	}

	company, err := svc.companyModel.CreateCompany(models.Company{
		Name:        name,
		Slug:        slug,
		Description: description,
		OwnerID:     owner.ID,
	})
	if err != nil {
		return models.Company{}, apperr.InternalWrap(err, "error creating company")
	}

	err = svc.companyModel.AddMember(models.CompanyMember{
		CompanyID:  company.ID,
		EmployeeID: owner.ID,
		Role:       "owner",
	})
	if err != nil {
		return models.Company{}, apperr.InternalWrap(err, "error adding owner as member")
	}

	return company, nil
}

func (svc *CompanyService) GetCompanyByID(companyID string) (models.Company, error) {
	company, err := svc.companyModel.GetByID(companyID)
	if err != nil {
		if errors.Is(err, sql.ErrNoRows) {
			return models.Company{}, apperr.CompanyNotFound()
		}
		return models.Company{}, apperr.InternalWrap(err, "error fetching company")
	}
	return company, nil
}

func (svc *CompanyService) GetCompanyBySlug(slug string) (models.Company, error) {
	company, err := svc.companyModel.GetBySlug(slug)
	if err != nil {
		if errors.Is(err, sql.ErrNoRows) {
			return models.Company{}, apperr.CompanyNotFound()
		}
		return models.Company{}, apperr.InternalWrap(err, "error fetching company by slug")
	}
	return company, nil
}

func (svc *CompanyService) GetCompaniesForEmployee(employeeID string) ([]models.CompanyWithMemberRole, error) {
	companies, err := svc.companyModel.GetCompaniesByEmployeeID(employeeID)
	if err != nil {
		return nil, apperr.InternalWrap(err, "error fetching companies for employee")
	}
	return companies, nil
}

func (svc *CompanyService) VerifyMembership(companyID, employeeID string) (models.CompanyMember, error) {
	member, err := svc.companyModel.GetMember(companyID, employeeID)
	if err != nil {
		if errors.Is(err, sql.ErrNoRows) {
			return models.CompanyMember{}, apperr.NotCompanyMember()
		}
		return models.CompanyMember{}, apperr.InternalWrap(err, "error verifying membership")
	}

	company, err := svc.companyModel.GetByID(companyID)
	if err != nil {
		if errors.Is(err, sql.ErrNoRows) {
			return models.CompanyMember{}, apperr.CompanyNotFound()
		}
		return models.CompanyMember{}, apperr.InternalWrap(err, "error fetching company")
	}

	if company.Status != "active" {
		return models.CompanyMember{}, apperr.CompanyInactive()
	}

	return member, nil
}

func (svc *CompanyService) AddMemberToCompany(companyID, employeeID, role string) error {
	_, err := svc.companyModel.GetMember(companyID, employeeID)
	if err == nil {
		return apperr.AlreadyCompanyMember()
	}

	err = svc.companyModel.AddMember(models.CompanyMember{
		CompanyID:  companyID,
		EmployeeID: employeeID,
		Role:       role,
	})
	if err != nil {
		return apperr.InternalWrap(err, "error adding member to company")
	}
	return nil
}

func (svc *CompanyService) RemoveMemberFromCompany(companyID, employeeID string) error {
	err := svc.companyModel.RemoveMember(companyID, employeeID)
	if err != nil {
		return apperr.InternalWrap(err, "error removing member from company")
	}
	return nil
}

func (svc *CompanyService) GetMembersByCompany(companyID string) ([]models.CompanyMember, error) {
	members, err := svc.companyModel.GetMembersByCompany(companyID)
	if err != nil {
		return nil, apperr.InternalWrap(err, "error fetching company members")
	}
	return members, nil
}

func (svc *CompanyService) UpdateMemberRole(companyID, employeeID, role string) error {
	err := svc.companyModel.UpdateMemberRole(companyID, employeeID, role)
	if err != nil {
		return apperr.InternalWrap(err, "error updating member role")
	}
	return nil
}
