package models_test

import (
	"database/sql"
	"testing"

	"github.com/rs/xid"
	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"

	"github.com/employeepro/backend/models"
	"github.com/employeepro/backend/testutil"
)

func TestCompanyModel_CreateCompany(t *testing.T) {
	db, cleanup := testutil.SetupTestDB(t)
	defer cleanup()

	companyModel, err := models.InitCompanyModel(db)
	require.NoError(t, err)

	userModel, err := models.InitUserModel(db)
	require.NoError(t, err)

	owner := models.User{
		ID:           xid.New().String(),
		Name:         "Test Owner",
		Email:        "owner@test.com",
		PasswordHash: "hashed",
		Role:         "owner",
	}
	_, err = userModel.InsertUser(owner)
	require.NoError(t, err)

	company, err := companyModel.CreateCompany(models.Company{
		Name:        "Test Corp",
		Slug:        "test-corp",
		Description: "A test company",
		OwnerID:     owner.ID,
	})
	require.NoError(t, err)
	assert.NotEmpty(t, company.ID)
	assert.Equal(t, "Test Corp", company.Name)
	assert.Equal(t, "test-corp", company.Slug)
	assert.Equal(t, "active", company.Status)
}

func TestCompanyModel_GetByID(t *testing.T) {
	db, cleanup := testutil.SetupTestDB(t)
	defer cleanup()

	companyModel, err := models.InitCompanyModel(db)
	require.NoError(t, err)

	company, err := companyModel.CreateCompany(models.Company{
		Name:    "Find Me Corp",
		Slug:    "find-me-corp",
		OwnerID: xid.New().String(),
	})
	require.NoError(t, err)

	found, err := companyModel.GetByID(company.ID)
	require.NoError(t, err)
	assert.Equal(t, company.ID, found.ID)
	assert.Equal(t, company.Name, found.Name)
}

func TestCompanyModel_GetByID_NotFound(t *testing.T) {
	db, cleanup := testutil.SetupTestDB(t)
	defer cleanup()

	companyModel, err := models.InitCompanyModel(db)
	require.NoError(t, err)

	_, err = companyModel.GetByID("nonexistent")
	assert.ErrorIs(t, err, sql.ErrNoRows)
}

func TestCompanyModel_GetBySlug(t *testing.T) {
	db, cleanup := testutil.SetupTestDB(t)
	defer cleanup()

	companyModel, err := models.InitCompanyModel(db)
	require.NoError(t, err)

	_, err = companyModel.CreateCompany(models.Company{
		Name:    "Slug Corp",
		Slug:    "unique-slug",
		OwnerID: xid.New().String(),
	})
	require.NoError(t, err)

	found, err := companyModel.GetBySlug("unique-slug")
	require.NoError(t, err)
	assert.Equal(t, "unique-slug", found.Slug)
}

func TestCompanyModel_SlugExists(t *testing.T) {
	db, cleanup := testutil.SetupTestDB(t)
	defer cleanup()

	companyModel, err := models.InitCompanyModel(db)
	require.NoError(t, err)

	_, err = companyModel.CreateCompany(models.Company{
		Name:    "Dup Corp",
		Slug:    "dup-slug",
		OwnerID: xid.New().String(),
	})
	require.NoError(t, err)

	exists, err := companyModel.SlugExists("dup-slug")
	require.NoError(t, err)
	assert.True(t, exists)

	exists, err = companyModel.SlugExists("nonexistent-slug")
	require.NoError(t, err)
	assert.False(t, exists)
}

func TestCompanyModel_AddMember(t *testing.T) {
	db, cleanup := testutil.SetupTestDB(t)
	defer cleanup()

	fixtures, err := testutil.CreateTestFixtures(db)
	require.NoError(t, err)

	companyModel, err := models.InitCompanyModel(db)
	require.NoError(t, err)

	newCompany, err := companyModel.CreateCompany(models.Company{
		Name:    "New Corp",
		Slug:    "new-corp-add-member",
		OwnerID: fixtures.Owner.ID,
	})
	require.NoError(t, err)

	err = companyModel.AddMember(models.CompanyMember{
		CompanyID:  newCompany.ID,
		EmployeeID: fixtures.Employee.ID,
		Role:       "employee",
	})
	require.NoError(t, err)

	member, err := companyModel.GetMember(newCompany.ID, fixtures.Employee.ID)
	require.NoError(t, err)
	assert.Equal(t, fixtures.Employee.ID, member.EmployeeID)
	assert.Equal(t, "employee", member.Role)
	assert.Equal(t, "active", member.Status)
}

func TestCompanyModel_GetMember_NotFound(t *testing.T) {
	db, cleanup := testutil.SetupTestDB(t)
	defer cleanup()

	companyModel, err := models.InitCompanyModel(db)
	require.NoError(t, err)

	_, err = companyModel.GetMember("nonexistent", "nonexistent")
	assert.ErrorIs(t, err, sql.ErrNoRows)
}

func TestCompanyModel_GetCompaniesByEmployeeID(t *testing.T) {
	db, cleanup := testutil.SetupTestDB(t)
	defer cleanup()

	fixtures, err := testutil.CreateTestFixtures(db)
	require.NoError(t, err)

	companyModel, err := models.InitCompanyModel(db)
	require.NoError(t, err)

	companies, err := companyModel.GetCompaniesByEmployeeID(fixtures.Employee.ID)
	require.NoError(t, err)
	assert.Len(t, companies, 1)
	assert.Equal(t, fixtures.CompanyID, companies[0].ID)
	assert.Equal(t, "employee", companies[0].MemberRole)
}

func TestCompanyModel_RemoveMember(t *testing.T) {
	db, cleanup := testutil.SetupTestDB(t)
	defer cleanup()

	fixtures, err := testutil.CreateTestFixtures(db)
	require.NoError(t, err)

	companyModel, err := models.InitCompanyModel(db)
	require.NoError(t, err)

	err = companyModel.RemoveMember(fixtures.CompanyID, fixtures.Employee.ID)
	require.NoError(t, err)

	_, err = companyModel.GetMember(fixtures.CompanyID, fixtures.Employee.ID)
	assert.ErrorIs(t, err, sql.ErrNoRows)
}

func TestCompanyModel_UpdateMemberRole(t *testing.T) {
	db, cleanup := testutil.SetupTestDB(t)
	defer cleanup()

	fixtures, err := testutil.CreateTestFixtures(db)
	require.NoError(t, err)

	companyModel, err := models.InitCompanyModel(db)
	require.NoError(t, err)

	err = companyModel.UpdateMemberRole(fixtures.CompanyID, fixtures.Employee.ID, "manager")
	require.NoError(t, err)

	member, err := companyModel.GetMember(fixtures.CompanyID, fixtures.Employee.ID)
	require.NoError(t, err)
	assert.Equal(t, "manager", member.Role)
}

func TestCompanyModel_GetMembersByCompany(t *testing.T) {
	db, cleanup := testutil.SetupTestDB(t)
	defer cleanup()

	fixtures, err := testutil.CreateTestFixtures(db)
	require.NoError(t, err)

	companyModel, err := models.InitCompanyModel(db)
	require.NoError(t, err)

	members, err := companyModel.GetMembersByCompany(fixtures.CompanyID)
	require.NoError(t, err)
	assert.Len(t, members, 4)
}

func TestCompanyModel_InsertWithCompanyID(t *testing.T) {
	db, cleanup := testutil.SetupTestDB(t)
	defer cleanup()

	fixtures, err := testutil.CreateTestFixtures(db)
	require.NoError(t, err)

	companyModel, err := models.InitCompanyModel(db)
	require.NoError(t, err)

	company2, err := companyModel.CreateCompany(models.Company{
		Name:    "Second Corp",
		Slug:    "second-corp",
		OwnerID: fixtures.Admin.ID,
	})
	require.NoError(t, err)

	err = companyModel.AddMember(models.CompanyMember{
		CompanyID:  company2.ID,
		EmployeeID: fixtures.Employee.ID,
		Role:       "employee",
	})
	require.NoError(t, err)

	companies, err := companyModel.GetCompaniesByEmployeeID(fixtures.Employee.ID)
	require.NoError(t, err)
	assert.Len(t, companies, 2)
}
