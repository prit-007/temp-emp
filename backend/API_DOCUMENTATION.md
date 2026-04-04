# EmployeePro API Documentation

## Base URL
```
http://localhost:3000/api/v1
```

## Authentication
All protected endpoints require authentication via JWT token. The token can be provided in two ways:
1. **Cookie**: `user_token` cookie (set automatically on login)
2. **Header**: `Authorization: Bearer <token>`

For company-scoped endpoints, the company context is extracted from the JWT token's `company_id` claim. Alternatively, it can be provided via the `X-Company-Id` header.

## Response Format
All responses follow the **JSend** format:

### Success Response
```json
{
  "status": "success",
  "data": { ... }
}
```

### Fail Response (4xx)
```json
{
  "status": "fail",
  "data": {
    "code": "ERROR_CODE",
    "message": "Human readable message",
    "details": "Optional details"
  }
}
```

### Error Response (5xx)
```json
{
  "status": "error",
  "message": "Internal server error"
}
```

---

## 1. Authentication Endpoints

### POST /login
Authenticate a user and receive a JWT token.

**Request Body:**
```json
{
  "email": "user@example.com",
  "password": "securepassword",
  "company_id": "optional-company-id"
}
```

**Response (200):**
```json
{
  "status": "success",
  "data": {
    "token": "jwt-token-string",
    "user": {
      "id": "user-id",
      "name": "John Doe",
      "email": "user@example.com",
      "role": "employee",
      "department_id": "dept-id",
      "status": "active"
    },
    "company_id": "company-id-or-null",
    "role": "employee"
  }
}
```

**Errors:**
- `401` - Invalid credentials
- `400` - Validation error

---

### POST /register
Register a new user account.

**Request Body:**
```json
{
  "first_name": "John",
  "last_name": "Doe",
  "email": "john@example.com",
  "password": "securepassword",
  "roles": "employee"
}
```

**Response (201):**
```json
{
  "status": "success",
  "data": {
    "id": "user-id",
    "name": "John Doe",
    "email": "john@example.com",
    "role": "employee",
    "status": "active",
    "joining_date": "2024-01-01T00:00:00Z"
  }
}
```

**Errors:**
- `400` - Validation error
- `409` - Email already exists
- `500` - Internal server error

---

### POST /select-company
**Protected** - Select a company context for the current session.

**Request Body:**
```json
{
  "company_id": "company-id"
}
```

**Response (200):**
```json
{
  "status": "success",
  "data": {
    "token": "new-jwt-token-with-company-context",
    "company_id": "company-id",
    "role": "employee"
  }
}
```

**Errors:**
- `401` - Unauthenticated
- `403` - Not a member of this company
- `400` - Validation error

---

## 2. Company Endpoints

### POST /companies
**Protected** - Create a new company. The authenticated user becomes the owner.

**Request Body:**
```json
{
  "name": "Acme Corporation",
  "slug": "acme-corp",
  "description": "Optional description"
}
```

**Response (201):**
```json
{
  "status": "success",
  "data": {
    "id": "company-id",
    "name": "Acme Corporation",
    "slug": "acme-corp",
    "description": "Optional description",
    "owner_id": "user-id",
    "status": "active",
    "created_at": "2024-01-01T00:00:00Z"
  }
}
```

**Errors:**
- `401` - Unauthenticated
- `409` - Company slug already exists
- `400` - Validation error

---

### GET /companies/my
**Protected** - Get all companies the authenticated user is a member of.

**Response (200):**
```json
{
  "status": "success",
  "data": [
    {
      "id": "company-id",
      "name": "Acme Corporation",
      "slug": "acme-corp",
      "description": "Optional description",
      "status": "active",
      "member_role": "owner",
      "created_at": "2024-01-01T00:00:00Z"
    }
  ]
}
```

---

### GET /companies/slug/:slug
**Protected** - Get a company by its slug.

**Response (200):**
```json
{
  "status": "success",
  "data": {
    "id": "company-id",
    "name": "Acme Corporation",
    "slug": "acme-corp",
    "status": "active"
  }
}
```

**Errors:**
- `404` - Company not found
- `401` - Unauthenticated

---

### GET /companies/:companyId
**Protected** - Get a company by ID.

**Response (200):**
```json
{
  "status": "success",
  "data": {
    "id": "company-id",
    "name": "Acme Corporation",
    "slug": "acme-corp",
    "status": "active"
  }
}
```

---

### GET /companies/:companyId/members
**Protected** - Get all members of a company.

**Response (200):**
```json
{
  "status": "success",
  "data": [
    {
      "id": "member-id",
      "company_id": "company-id",
      "employee_id": "user-id",
      "role": "owner",
      "status": "active",
      "joined_at": "2024-01-01T00:00:00Z"
    }
  ]
}
```

---

### POST /companies/:companyId/members
**Protected** - **Requires: Admin/Owner** - Add a member to a company.

**Request Body:**
```json
{
  "employee_id": "user-id",
  "role": "employee"
}
```

**Response (200):**
```json
{
  "status": "success",
  "data": {
    "message": "member added successfully"
  }
}
```

**Errors:**
- `403` - Insufficient permissions
- `409` - Already a member
- `401` - Unauthenticated

---

### DELETE /companies/:companyId/members/:employeeId
**Protected** - **Requires: Admin/Owner** - Remove a member from a company.

**Response (200):**
```json
{
  "status": "success",
  "data": {
    "message": "member removed successfully"
  }
}
```

---

## 3. Employee Import Endpoints

### GET /employees/import/template
**Protected** - **Requires: Admin/Owner** - Get the import template structure.

**Response (200):**
```json
{
  "status": "success",
  "data": {
    "columns": ["name", "email", "phone", "department", "role", "joining_date", "manager_email"],
    "sample": [
      {
        "name": "John Doe",
        "email": "john@example.com",
        "phone": "+1234567890",
        "department": "Engineering",
        "role": "employee",
        "joining_date": "2024-01-15",
        "manager_email": "manager@example.com"
      }
    ]
  }
}
```

---

### POST /employees/import/preview
**Protected** - **Requires: Admin/Owner** - Preview and validate an import file without executing.

**Request:** `multipart/form-data`
- `file`: CSV or Excel file (.csv, .xlsx, .xls)

**Response (200):**
```json
{
  "status": "success",
  "data": {
    "total_rows": 10,
    "valid_rows": 8,
    "invalid_rows": 2,
    "records": [
      {
        "row_number": 2,
        "name": "John Doe",
        "email": "john@example.com",
        "role": "employee",
        "department": "Engineering",
        "status": "pending"
      },
      {
        "row_number": 3,
        "name": "",
        "email": "invalid-email",
        "status": "failed",
        "error_message": "name is required"
      }
    ]
  }
}
```

**Errors:**
- `400` - Invalid file format, missing required columns, or file too large (>1000 rows)
- `401` - Unauthenticated
- `403` - Insufficient permissions

---

### POST /employees/import/execute
**Protected** - **Requires: Admin/Owner** - Execute bulk employee import.

**Request:** `multipart/form-data`
- `file`: CSV or Excel file (.csv, .xlsx, .xls)

**Response (200):**
```json
{
  "status": "success",
  "data": {
    "total_rows": 10,
    "success_count": 8,
    "failure_count": 2,
    "records": [
      {
        "row_number": 2,
        "name": "John Doe",
        "email": "john@example.com",
        "status": "success",
        "employee_id": "generated-user-id"
      },
      {
        "row_number": 3,
        "name": "",
        "email": "invalid-email",
        "status": "failed",
        "error_message": "name is required"
      }
    ],
    "imported_at": "2024-01-01T00:00:00Z",
    "imported_by": "admin-user-id",
    "company_id": "company-id"
  }
}
```

**Notes:**
- Passwords are auto-generated (12 characters, secure random) for imported employees
- Employees are automatically added to the current company
- Invalid rows are skipped with error messages
- Maximum 1000 rows per import

---

## 4. Attendance Endpoints

### POST /attendance/punch-in
**Protected** - Requires company context.

**Request Body:**
```json
{
  "employee_id": "employee-id",
  "idempotency_key": "unique-key"
}
```

**Response (200):**
```json
{
  "status": "success",
  "data": {
    "message": "Punched in successfully"
  }
}
```

---

### POST /attendance/punch-out
**Protected** - Requires company context.

**Request Body:**
```json
{
  "employee_id": "employee-id",
  "idempotency_key": "unique-key"
}
```

---

### GET /attendance/summary
**Protected** - Requires company context.

**Query Parameters:**
- `employee_id` (required)
- `date` (required, format: YYYY-MM-DD)

---

## 5. Leave Endpoints

### GET /leaves/types
**Protected** - Requires company context.

### POST /leaves/request
**Protected** - Requires company context.

**Request Body:**
```json
{
  "leave_type_id": "type-id",
  "start_date": "2024-01-15",
  "end_date": "2024-01-17",
  "reason": "Personal reasons"
}
```

### GET /leaves/my-requests
**Protected** - Requires company context.

### GET /leaves/balances
**Protected** - Requires company context.

**Query Parameters:**
- `year` (optional)

### POST /leaves/cancel
**Protected** - Requires company context.

### GET /leaves/pending
**Protected** - Requires company context. **Requires: Manager/Owner/Admin**

### POST /leaves/approve
**Protected** - Requires company context. **Requires: Manager/Owner/Admin**

### POST /leaves/reject
**Protected** - Requires company context. **Requires: Manager/Owner/Admin**

---

## 6. Task Endpoints

### POST /tasks
**Protected** - Requires company context.

**Request Body:**
```json
{
  "title": "Fix login bug",
  "description": "Users unable to login after password reset",
  "assigned_to": "employee-id",
  "priority": "high",
  "deadline": "2024-01-20",
  "estimated_hours": 4,
  "category": "bug"
}
```

### GET /tasks/my
**Protected** - Requires company context.

### GET /tasks/team
**Protected** - Requires company context. **Requires: Manager/Owner/Admin**

**Request Body:**
```json
{
  "member_ids": ["emp1", "emp2"]
}
```

### GET /tasks/:id
**Protected** - Requires company context.

### PATCH /tasks/:id/status
**Protected** - Requires company context.

**Request Body:**
```json
{
  "status": "in_progress"
}
```

Valid statuses: `todo`, `in_progress`, `review`, `done`

### PATCH /tasks/:id
**Protected** - Requires company context.

### DELETE /tasks/:id
**Protected** - Requires company context. (Soft delete)

### POST /tasks/:id/time
**Protected** - Requires company context.

**Request Body:**
```json
{
  "hours": 2.5
}
```

---

## 7. Payroll Endpoints

### GET /payroll/ledger
**Protected** - Requires company context.

**Query Parameters:**
- `employee_id` (required)
- `month` (required, format: YYYY-MM)

### POST /payroll/ledger
**Protected** - Requires company context. **Requires: Admin/Owner**

### POST /payroll/approve
**Protected** - Requires company context. **Requires: Admin/Owner**

### POST /payroll/reverse
**Protected** - Requires company context. **Requires: Admin/Owner**

---

## 8. Location Endpoints

### POST /location/ping
**Protected** - Requires company context.

**Request Body:**
```json
{
  "latitude": 40.7128,
  "longitude": -74.0060,
  "accuracy": 10.5
}
```

### GET /location/my
**Protected** - Requires company context.

### POST /location/active
**Protected** - Requires company context.

**Request Body:**
```json
{
  "employee_ids": ["emp1", "emp2"]
}
```

### GET /location/history/:id
**Protected** - Requires company context.

**Query Parameters:**
- `since` (optional, RFC3339 format, defaults to 24 hours ago)

---

## 9. Health Check

### GET /healthz
**Public** - Check API health.

**Response (200):**
```json
{
  "status": "ok"
}
```

---

## RBAC Matrix

| Endpoint | Employee | Manager | Admin | Owner |
|----------|----------|---------|-------|-------|
| `/login`, `/register` | ✅ | ✅ | ✅ | ✅ |
| `/select-company` | ✅ | ✅ | ✅ | ✅ |
| `/companies/*` | ✅ | ✅ | ✅ | ✅ |
| `/employees/import/*` | ❌ | ❌ | ✅ | ✅ |
| `/attendance/*` | ✅ | ✅ | ✅ | ✅ |
| `/leaves/*` (read) | ✅ | ✅ | ✅ | ✅ |
| `/leaves/approve`, `/reject`, `/pending` | ❌ | ✅ | ✅ | ✅ |
| `/tasks/*` | ✅ | ✅ | ✅ | ✅ |
| `/tasks/team` | ❌ | ✅ | ✅ | ✅ |
| `/payroll/ledger` (read) | ✅ | ✅ | ✅ | ✅ |
| `/payroll/ledger` (write), `/approve`, `/reverse` | ❌ | ❌ | ✅ | ✅ |
| `/location/*` | ✅ | ✅ | ✅ | ✅ |

---

## Error Codes

| Code | HTTP Status | Description |
|------|-------------|-------------|
| `INTERNAL_ERROR` | 500 | Internal server error |
| `VALIDATION_ERROR` | 400 | Request validation failed |
| `NOT_FOUND` | 404 | Resource not found |
| `UNAUTHORIZED` | 401 | Authentication required or invalid |
| `FORBIDDEN` | 403 | Insufficient permissions |
| `CONFLICT` | 409 | Resource conflict (duplicate) |
| `BAD_REQUEST` | 400 | Malformed request |
| `COMPANY_NOT_FOUND` | 404 | Company does not exist |
| `COMPANY_INACTIVE` | 403 | Company is suspended/inactive |
| `NOT_COMPANY_MEMBER` | 403 | User is not a member of the company |
| `COMPANY_SLUG_EXISTS` | 409 | Company slug already taken |
| `ALREADY_COMPANY_MEMBER` | 409 | User is already a member |
| `USER_NOT_FOUND` | 404 | User does not exist |
| `INVALID_CREDENTIALS` | 401 | Wrong email or password |
| `DUPLICATE_EMAIL` | 409 | Email already registered |
| `RECORD_NOT_FOUND` | 404 | Record does not exist |
| `RECORD_CONFLICT` | 409 | Record already exists |
