# TODO — EmployeePro

Last Updated: 2026-04-04

---

## ✅ Completed

### Backend (Go)
- [x] Multi-company architecture (companies + company_members tables)
- [x] JWT with company_id + role claims
- [x] Auth middleware with company context + Bearer token support
- [x] RBAC middleware (fixed to read role from JWT claims)
- [x] Comprehensive error handling package (`pkg/errors/`)
- [x] Graceful shutdown (HTTP, Redis, DB, Watermill)
- [x] Bulk employee import (CSV/Excel) with preview, validation, auto-passwords
- [x] Password reset flow (token-based)
- [x] Company-scoped models: attendance, tasks, leave, location, payroll
- [x] Company-scoped services and controllers
- [x] Shift management (CRUD + industry defaults for 8 industries)
- [x] Overtime tracking (request/approve/reject with rate multipliers)
- [x] Branch management (multi-location with geofencing)
- [x] Organization units (departments/divisions/teams hierarchy)
- [x] Calendar events (holidays, birthdays, meetings, deadlines)
- [x] Reminder/notification system
- [x] Project tracking (projects + members + task association)
- [x] Reports (company summary, attendance, leave, payroll)
- [x] Leave type management CRUD (admin-only)
- [x] Industry defaults for 8 industries (IT, Manufacturing, Healthcare, Retail, Construction, Education, Hospitality, Logistics)
- [x] SQLite test database (pure-Go, no CGO)
- [x] 80+ TDD tests across models, services, JWT, middlewares, utils
- [x] **GeofenceService** - Haversine distance calculation, geofence validation with strict/warn modes
- [x] **WebSocketManager** - Connection pool, broadcast messaging, online user tracking
- [x] **Location Controller** - Geofence validation before recording location pings
- [x] **WebSocket endpoint** - `/api/v1/location/ws` with JWT auth for real-time streaming

### Frontend (Flutter)
- [x] Company selection/creation flow
- [x] Company switcher in AppBar
- [x] Role-based dashboard routing (Admin, Manager, Employee)
- [x] Admin Dashboard (9-card grid, stats, activity feed)
- [x] Manager Dashboard (team tasks, leave approvals, pending list)
- [x] Bulk employee import screen (stepper: select → preview → results)
- [x] Company calendar screen (events, create dialog, color-coded types)
- [x] Reports screen (4 tabs: Summary, Attendance, Leave, Payroll)
- [x] Leave type management screen (admin CRUD)
- [x] Company settings screen (5 tabs: General, Shifts, Branches, Org Chart, Industry)
- [x] Overtime tracking screen (my overtime + pending approvals)
- [x] Org chart visualization (hierarchical tree)
- [x] Industry onboarding wizard (4-step: Industry → Size → Preferences → Review)
- [x] API endpoints for all new features
- [x] **BackgroundLocationService** - Periodic GPS tracking (5-min default, 30-min battery saver)
- [x] **WebSocketService** - Real-time location updates with auto-reconnect
- [x] **Location Screen Integration** - Live tracking with WebSocket, toggle controls
- [x] **Material 3 Design System** - Modern theme with Indigo/Emerald/Amber palette
- [x] **UI Component Library** - 7 reusable widgets (Button, Card, TextField, StatCard, Badge, Avatar, EmptyState)
- [x] **Error Handling System** - Typed errors, ErrorHandler service, ErrorBoundary widget
- [x] **Global Error Catching** - Flutter & platform error handling with logging

### Documentation
- [x] API_DOCUMENTATION.md (complete endpoint docs)
- [x] README.md (full project overview)

---

## 🚧 In Progress

### Phase 2: UI/UX Redesign
- [x] Modern Material 3 design system
- [x] UI component library (7 widgets)
- [x] Error handling system
- [ ] **Redesign login screen** - Apply new theme and components
- [ ] **Redesign dashboard screens** - Use StatCards and modern layout
- [ ] **Update location screen** - Modern UI with new components
- [ ] **Update attendance screen** - Modern punch clock UI
- [ ] **Update other screens** - Apply new design system across app
- [ ] **Add animations** - Using `flutter_animate` package
- [ ] **Test error handling** - Verify all error scenarios work correctly

---

## 📋 To Be Done

### Backend
- [ ] Email notification service (password reset emails, import results)
- [ ] File upload service (employee photos, documents — MinIO/S3)
- [ ] Audit logging (who changed what, when)
- [ ] Data export (CSV/PDF reports)
- [ ] API rate limiting
- [ ] Background worker for scheduled reminders
- [ ] Payroll auto-calculation engine
- [ ] Attendance anomaly detection (late, early leave, missing punch)
- [ ] Multi-language support (i18n)
- [ ] API versioning strategy
- [ ] OpenAPI/Swagger spec generation

### Frontend
- [ ] Employee profile screen (edit, view, documents)
- [ ] Employee list screen with search/filter
- [ ] Payroll slip view for employees
- [ ] Notification center (in-app reminders)
- [ ] Dark mode toggle (theme already supports it)
- [ ] Offline mode (cache attendance punches)
- [ ] Push notifications (self-hosted via Gotify)
- [ ] Attendance history with calendar view
- [ ] Leave balance widget on dashboard
- [ ] Task detail screen with time logging
- [ ] Project management screen
- [ ] Settings screen for user preferences
- [ ] Integration tests (golden tests, widget tests)
- [ ] Remove legacy/unused screens (lib/screens/)
- [ ] Fix legacy Flutter test files (leave_models_test.dart, task_model_test.dart)

### DevOps
- [ ] Docker Compose (PostgreSQL, Redis, Go backend)
- [ ] CI/CD pipeline (GitHub Actions)
- [ ] Database backup/restore scripts
- [ ] Production deployment guide
- [ ] Health check endpoints with DB/Redis status
- [ ] Logging aggregation (structured JSON logs)
- [ ] Monitoring dashboard (Grafana + Prometheus)

---

## 💡 Enhancements (Future)

- [ ] Biometric attendance (face recognition via OpenCV)
- [ ] Employee self-service portal (web)
- [ ] Manager approval dashboard (web)
- [ ] Payroll bank transfer integration
- [ ] Tax calculation engine (country-specific)
- [ ] Performance review module
- [ ] Training/certification tracking
- [ ] Asset management (laptops, phones, vehicles)
- [ ] Expense claims workflow
- [ ] Document management system
- [ ] Chat/messaging between employees
- [ ] Mobile app deep linking
- [ ] Web push notifications
- [ ] Multi-tenant SaaS mode (if needed)
- [ ] GraphQL API layer
- [ ] Mobile biometric auth (fingerprint/face ID)
- [ ] QR code attendance
- [ ] NFC card attendance
- [ ] Shift swapping between employees
- [ ] Employee referral tracking
- [ ] Exit interview workflow
- [ ] Compliance reporting (labor law, OSHA)

---

## 🐛 Known Issues

1. **Legacy Flutter tests** — `leave_models_test.dart` and `task_model_test.dart` have type mismatches from model changes
2. **Legacy screens** — `lib/screens/` directory contains prototype UI not yet migrated to feature-first architecture
3. **Firebase** — Still declared in pubspec.yaml but not used (should be removed)
4. **Email** — Password reset generates tokens but doesn't send emails (token returned in response for development)
5. **Location services incomplete** — BackgroundLocationService and WebSocketService referenced but files not yet created
