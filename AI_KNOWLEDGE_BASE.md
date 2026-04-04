# EmployeePro (ems-flutter) - AI Knowledge Base
*Last Updated: 2026-03-31*

## 1. Project Overview

**EmployeePro** is a cross-platform Flutter application for Employee Management System (EMS) workflows. It targets HR administrators and employees with features including:

- **Admin Dashboard**: Time tracking, quick links, recent activity
- **Employee Management**: Department organization, employee directory  
- **Attendance Tracking**: Weekly/monthly views with calendar integration
- **Task Management**: Kanban board for task organization
- **Salary Management**: Salary breakdown visualization
- **Leave Management**: Leave application forms
- **User Dashboard**: Employee-side features with bottom navigation

**Current Status**: UI-first prototype with backend integration gaps. Firebase is configured but not actively used for authentication or data persistence.

## 2. Tech Stack & Dependencies

### Core Flutter/Dart
- Flutter SDK (Dart >= 3.4.3 < 4.0.0)
- flutter_lints, intl

### UI/Interaction Packages
- `awesome_bottom_bar`: Bottom navigation
- `simple_ripple_animation`: Button animations
- `smooth_page_indicator`: Onboarding indicators
- `table_calendar`: Calendar views
- `date_picker_timeline`: Date selection

### Data/File Handling
- `file_picker`: File selection
- `csv`, `excel`: File parsing
- `json_serializable`: Model serialization (declared but unused)
- `uuid`: Unique identifiers
- `shared_preferences`: Local persistence

### Firebase Stack (Declared but Not Integrated)
- `firebase_core`: Initialized only
- `firebase_auth`: Declared, not used
- `cloud_firestore`: Declared, not used

## 3. Architecture Assessment

### Current Structure
```
lib/
├── assets/           # Theme, images
├── models/           # Employee model
├── screens/
│   ├── admin/        # Admin features (dashboard, employee list, file import)
│   ├── commons/      # Shared features (attendance, kanban, login, welcome)
│   └── user/         # Employee features (dashboard, home, leave)
├── firebase_options.dart
└── main.dart
```

### Patterns Used
- **State Management**: Basic `setState()` throughout
- **Navigation**: Direct `Navigator.push()` without routing system
- **Data Handling**: FileService for CSV/JSON/Excel parsing
- **Theming**: Custom theme in `custom_theme.dart`

### Architecture Issues
1. **No separation of concerns**: UI, business logic, and data are mixed
2. **No state management solution**: No Provider, Riverpod, or BLoC
3. **Large monolithic files**: Admin dashboard (574 lines), employee list (470 lines)
4. **No dependency injection**: Services instantiated directly
5. **No routing system**: Navigation hardcoded everywhere

## 4. Data Model Architecture

### Employee Model (`lib/models/Employee.dart`)
Fields:
- id, name, department, email, contact

Constructors/mappers:
- `fromJson(Map<String, dynamic>)`
- `fromCsv(List<String>)`
- `fromExcel(Map<String, dynamic>)`

**Issue**: Model supports import workflows but not tied to persistent repository/service abstraction.

### Task Models (Duplication)
Two task definitions exist:
1. **Local kanban task class** inside `kanban_board.dart` (UI-focused)
2. **Structured Task class** in `board_task.dart` (persistence-oriented)

**Implication**: Domain model duplication needs consolidation.

## 5. Feature Implementation Status

### Implemented/Functional
- Firebase app initialization
- Admin dashboard navigation to key modules
- Punch clock interaction and local persistence
- Attendance date navigation and derived metrics display
- Kanban drag-and-drop interactions (in-memory)
- Leave form input interactions and date/file picking
- Salary chart rendering

### Partially Implemented/Placeholder
- Employee search/filter logic
- Leave submission backend flow
- Notification/chat/leave request quick link actions
- Full login/authentication flow
- User dashboard non-home tabs (placeholders)
- Warning page action logic
- File parsing robustness for external file paths

## 6. Code Quality Assessment

### Strengths
1. **Modern UI Design**: Gradient cards, proper spacing, visual hierarchy
2. **Consistent Theme**: Purple/yellow color scheme throughout
3. **Professional Components**: Well-designed cards, buttons, navigation
4. **Responsive Layouts**: Uses `MediaQuery` for adaptive sizing
5. **Well-Implemented Widgets**: 
   - PunchClock with animations and break tracking
   - Attendance system with calendar views
   - File import service with multi-format support
   - Kanban board with drag-and-drop

### Weaknesses
1. **Inconsistent Naming**: Mixed casing (`LoginScreen.dart` vs `employee_list_page.dart`)
2. **Duplicate Code**: Timer logic repeated in admin and user dashboards
3. **Dead Code**: Placeholder widgets, unused imports
4. **Hardcoded Values**: Employee data, static images
5. **No Error Handling**: Minimal try-catch, no error UI
6. **No Input Validation**: Forms don't validate user inputs

## 7. Security & Backend Gaps

1. **Firebase Not Integrated**: Only configured, not used for auth or data
2. **No Authentication Flow**: Login UI exists but no actual auth implementation
3. **API Keys Exposed**: In `firebase_options.dart` (though public keys)
4. **No Authorization Checks**: No role-based access control
5. **File Parsing Issues**: CSV/JSON parsing uses `rootBundle.loadString()` which assumes bundled assets, not external files

## 8. Performance Issues

1. **No Lazy Loading**: Large lists load all at once
2. **No Image Caching**: Network images not cached
3. **Improper Disposal**: Some `Timer` instances not properly cancelled
4. **No Rebuild Optimization**: Using `setState()` without checks

## 9. Improvement Areas

### Critical (Immediate)
1. **Implement State Management**: Add Provider/Riverpod for centralized state
2. **Add Authentication**: Integrate Firebase Auth with proper login flow
3. **Create Navigation System**: Implement `go_router` or named routes
4. **Extract Reusable Widgets**: Create a components library

### High Priority
5. **Add Error Handling**: Try-catch blocks with user-friendly messages
6. **Implement Input Validation**: Form validation for all user inputs
7. **Add Loading States**: Progress indicators for async operations
8. **Fix Naming Conventions**: Standardize to snake_case for files, PascalCase for classes

### Medium Priority
9. **Adopt Clean Architecture**: Separate into presentation, domain, data layers
10. **Add Repository Pattern**: Abstract data sources behind interfaces
11. **Implement Comprehensive Testing**: Unit, widget, and integration tests
12. **Add Localization**: Support multiple languages

## 10. Recommended Architecture Target

Based on the `TODO.md` roadmap, the project is migrating to:
- **Backend**: Golang (Go Fiber framework), PostgreSQL
- **Frontend**: Flutter with feature-first architecture
- **Methodology**: Strict Test-Driven Development (TDD)
- **Structure**: Monorepo with backend/, frontend/, shared/ directories

### Target Frontend Structure
```
frontend/lib/
├── core/             # Shared utilities, API clients, themes
├── features/         # Feature-first architecture
│   ├── attendance/   # Presentation, Domain, Data layers
│   ├── auth/
│   ├── kanban/
│   └── leave/
└── main.dart
```

## 11. Key Files Reference

### Critical Files
- `lib/main.dart`: App bootstrap, Firebase initialization
- `lib/firebase_options.dart`: Firebase configuration
- `lib/assets/theme/custom_theme.dart`: Theme definition
- `lib/models/Employee.dart`: Employee data model
- `lib/screens/admin/admin_dashboard/admin_dashboard_page.dart`: Admin home
- `lib/screens/commons/widgets/punch_clock.dart`: Well-implemented punch clock widget
- `lib/screens/commons/attendance/attendance_page.dart`: Attendance tracking
- `lib/screens/commons/kanban_task/kanban_board.dart`: Kanban board implementation
- `pubspec.yaml`: Dependencies and project configuration

### Documentation Files
- `PROJECT_CURRENT_STATE.md`: Detailed current state analysis
- `TODO.md`: Development roadmap and migration plan
- `README.md`: Project readme

## 12. Overall Rating

| Category | Score | Comments |
|----------|-------|----------|
| **UI/UX Design** | 8/10 | Attractive, modern interface with good visual hierarchy |
| **Code Quality** | 4/10 | Mixed concerns, duplicates, no error handling |
| **Architecture** | 3/10 | No clear patterns, monolithic screens |
| **Feature Completeness** | 6/10 | Core features implemented but not connected |
| **Security** | 2/10 | No real authentication or data protection |
| **Performance** | 5/10 | Basic but missing optimizations |
| **Maintainability** | 4/10 | Hard to extend without refactoring |

**Overall Score: 5.5/10**

## 13. Quick Start Commands

```bash
# Get dependencies
flutter pub get

# Check Flutter setup
flutter doctor

# Run the app
flutter run

# Analyze code
flutter analyze

# Run tests
flutter test
```

## 14. Context for AI Models

This project is a Flutter employee management system prototype with:
- **Strong UI foundation** with modern design patterns
- **Multiple feature implementations** but lacking backend integration
- **Mixed code quality** with both well-implemented widgets and poor practices
- **Active migration plan** to Golang backend with TDD methodology
- **Firebase configuration present** but not integrated into workflows
- **Multiple platform targets** (Android, iOS, Web, Windows, Linux, macOS)

When working with this codebase:
1. Follow existing patterns in similar files
2. Check for duplicates before implementing new features
3. Focus on the migration roadmap in `TODO.md` for direction
4. Use the strong UI widgets as reference for quality implementation
5. Address the architectural gaps systematically