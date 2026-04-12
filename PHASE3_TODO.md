# Phase 3: Enhanced Features - TODO

> EmployeePro Enhancement Phase - Implementing missing features and future improvements

---

## 🎯 Overview

This branch focuses on implementing unimplemented features identified in:
- [README.md](README.md) - Feature Matrix
- [AGENTS.md](.opencode/AGENTS.md) - Future phases
- [MERGE_REQUEST.md](MERGE_REQUEST.md) - Phase 1 & 2 completion

---

## 📋 TODO List

### High Priority

| # | Feature | Description | Status |
|---|---------|-------------|--------|
| 1 | **Email Notifications** | SMTP-based notifications for leave approvals, reminders | 🔴 Not Started |
| 2 | **File Uploads** | Document management, profile images, attachments | 🔴 Not Started |
| 3 | **Push Notifications** | Firebase Cloud Messaging for mobile | 🔴 Not Started |
| 4 | **Offline Mode** | Drift SQLite for offline data persistence | 🔴 Not Started |

### Medium Priority

| # | Feature | Description | Status |
|---|---------|-------------|--------|
| 5 | **Multi-language (i18n)** | Flutter intl for global teams | 🔴 Not Started |
| 6 | **Advanced Analytics** | Custom dashboards, AI insights | 🔴 Not Started |
| 7 | **Internal Team Chat** | Real-time messaging | 🔴 Not Started |
| 8 | **Advanced Scheduling** | Drag-drop shift planning | 🔴 Not Started |

### Low Priority

| # | Feature | Description | Status |
|---|---------|-------------|--------|
| 9 | **Custom Webhooks** | Event-driven integrations | 🔴 Not Started |
| 10 | **Document Management** | Contracts, ID verification | 🔴 Not Started |

---

## 📝 Detailed Implementation Plans

### 1. Email Notifications

**Backend:**
- [ ] Create `services/email.go`
- [ ] Add SMTP configuration to config
- [ ] Implement email templates
- [ ] Add queue via Watermill for async sending

**Triggers:**
- Leave request submitted
- Leave approved/rejected
- Overtime request
- Payroll processed
- Password reset
- Company invitation

**Frontend:**
- [ ] Add email preferences screen
- [ ] Toggle notifications per type

---

### 2. File Uploads

**Backend:**
- [ ] Add MinIO/S3 integration or local storage
- [ ] Create `controllers/api/v1/upload_controller.go`
- [ ] Add file validation (type, size)
- [ ] Create `models/file.go`

**Frontend:**
- [ ] Add file picker to employee profile
- [ ] Add document upload to onboarding
- [ ] Support for profile images, PDFs

---

### 3. Push Notifications

**Backend:**
- [ ] Firebase Admin SDK integration
- [ ] Create `services/notification.go`
- [ ] Store FCM tokens per user

**Frontend:**
- [ ] Firebase Cloud Messaging setup
- [ ] Request notification permissions
- [ ] Handle background messages
- [ ] Create notification center UI

---

### 4. Offline Mode (Drift)

**Frontend:**
- [ ] Add `drift` package to pubspec.yaml
- [ ] Create `local_database.dart`
- [ ] Implement sync service
- [ ] Cache: Employees, Leave Types, Shifts, Settings
- [ ] Queue: Attendance punches, Leave requests (when offline)

**Flow:**
1. User punches in offline → Save to Drift
2. Connectivity restored → Sync to backend
3. Resolve conflicts (timestamp-based)

---

### 5. Multi-language (i18n)

**Frontend:**
- [ ] Add `flutter_localizations`
- [ ] Create `lib/l10n/` arb files
- [ ] Support: English, Hindi, Spanish, Arabic, French

**Backend:**
- [ ] Store translations in database
- [ ] Add locale parameter to API

---

### 6. Advanced Analytics

**Frontend:**
- [ ] Add chart library (fl_chart)
- [ ] Create analytics dashboard
- [ ] Custom report builder
- [ ] Export to PDF/Excel

**Backend:**
- [ ] Create aggregation queries
- [ ] Add analytics endpoints

---

### 7. Internal Team Chat

**Backend:**
- [ ] Create `models/chat_message.go`
- [ ] WebSocket for real-time chat
- [ ] File attachment support
- [ ] Channel/Group support

**Frontend:**
- [ ] Chat UI with message bubbles
- [ ] Real-time updates via WebSocket
- [ ] File attachment picker

---

### 8. Advanced Scheduling

**Frontend:**
- [ ] Drag-drop calendar view
- [ ] Shift swap requests
- [ ] Availability management
- [ ] Conflict detection

---

### 9. Custom Webhooks

**Backend:**
- [ ] Create `models/webhook.go`
- [ ] Admin UI to configure webhooks
- [ ] Event triggers (employee.created, leave.approved, etc.)
- [ ] Retry logic with exponential backoff

---

### 10. Document Management

**Backend:**
- [ ] Create `models/document.go`
- [ ] Version control
- [ ] E-signature support
- [ ] Expiry reminders

**Frontend:**
- [ ] Document list view
- [ ] Upload/download
- [ ] Preview (PDF, images)

---

## 🗂️ Project Structure Updates

### Backend New Files

```
backend/
├── controllers/api/v1/
│   ├── email_controller.go      # NEW
│   ├── upload_controller.go     # NEW
│   └── webhook_controller.go   # NEW
├── models/
│   ├── chat_message.go          # NEW
│   ├── document.go              # NEW
│   └── webhook.go               # NEW
├── services/
│   ├── email.go                 # NEW
│   ├── notification.go           # NEW
│   ├── chat.go                  # NEW
│   └── webhook.go               # NEW
└── database/migrations/
    ├── 000007_add_email_queue.up.sql    # NEW
    ├── 000008_add_documents.up.sql      # NEW
    └── 000009_add_chat_messages.up.sql # NEW
```

### Frontend New Features

```
frontend/lib/
├── features/
│   ├── chat/                    # NEW
│   │   ├── data/
│   │   ├── presentation/
│   │   └── providers/
│   ├── notifications/          # NEW
│   │   ├── data/
│   │   ├── presentation/
│   │   └── providers/
│   ├── analytics/              # NEW
│   │   ├── data/
│   │   ├── presentation/
│   │   └── providers/
│   ├── documents/              # NEW
│   │   ├── data/
│   │   ├── presentation/
│   │   └── providers/
│   └── settings/
│       └── preferences/         # NEW (email, notification settings)
├── l10n/                        # NEW (i18n)
│   ├── app_en.arb
│   ├── app_hi.arb
│   └── app_es.arb
└── local/                      # NEW (Drift database)
    └── local_database.dart
```

---

## ✅ Completion Criteria

- [ ] All High Priority features implemented
- [ ] 80+ existing tests still passing
- [ ] New tests for all features
- [ ] Documentation updated
- [ ] No breaking changes
- [ ] Flutter analyze passes

---

## 📅 Estimated Timeline

| Phase | Features | Estimated Time |
|-------|----------|----------------|
| 3.1 | Email + Push Notifications | 2 weeks |
| 3.2 | File Uploads + Offline Mode | 2 weeks |
| 3.3 | i18n + Chat | 2 weeks |
| 3.4 | Analytics + Scheduling | 2 weeks |
| 3.5 | Webhooks + Documents | 2 weeks |

**Total: ~10 weeks**

---

## 🤝 Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md) for guidelines.

---

*Last Updated: 2026-04-12*
