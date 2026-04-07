package constants

// Context keys
const ContextUid = "uid"
const ContextCompanyId = "company_id"
const ContextRole = "role"
const CookieUser = "user_token"
const HeaderCompanyId = "X-Company-Id"

// Param names
const ParamUid = "userId"
const ParamEmployeeId = "employeeId"
const ParamCompanyId = "companyId"

// Error messages
const Unauthenticated = "unauthenticated"
const ErrUnauthenticated = "error while checking user identity"
const InvalidCredentials = "invalid credentials" //nolint:gosec // G101: false positive - this is an error message string, not a credential
const ErrLoginUser = "error while login user"
const ErrInsertUser = "error while inserting user"
const ErrGetUser = "error while getting user"
const UserNotExist = "user does not exist"
const CompanyRequired = "company context required"
const CompanyNotFound = "company not found"
const NotCompanyMember = "you are not a member of this company"
const CompanySlugExists = "company slug already exists"

// Event names
const EventUserRegistered = "user.registered"
const EventAttendancePunched = "attendance.punched"
const EventPayrollCreated = "payroll.created"
const EventCompanyCreated = "company.created"
const EventCompanyMemberAdded = "company.member_added"
const EventCompanyMemberRemoved = "company.member_removed"

// Company member roles
const RoleOwner = "owner"
const RoleAdmin = "admin"
const RoleManager = "manager"
const RoleEmployee = "employee"

// Company statuses
const CompanyStatusActive = "active"
const CompanyStatusInactive = "inactive"
const CompanyStatusSuspended = "suspended"
