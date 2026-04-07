import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:emp_manage_system/features/auth/presentation/providers/auth_provider.dart';
import 'package:emp_manage_system/core/services/api_services.dart';

class AuthState {
  final bool isAuthenticated;
  final bool hasCompany;
  final Map<String, dynamic>? user;
  final String? companyId;
  final String? role;
  final bool isLoading;
  final String? error;

  AuthState({
    this.isAuthenticated = false,
    this.hasCompany = false,
    this.user,
    this.companyId,
    this.role,
    this.isLoading = false,
    this.error,
  });

  AuthState copyWith({
    bool? isAuthenticated,
    bool? hasCompany,
    Map<String, dynamic>? user,
    String? companyId,
    String? role,
    bool? isLoading,
    String? error,
  }) {
    return AuthState(
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      hasCompany: hasCompany ?? this.hasCompany,
      user: user ?? this.user,
      companyId: companyId ?? this.companyId,
      role: role ?? this.role,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  final AuthService _authService;
  final CompanyService _companyService;

  AuthNotifier(this._authService, this._companyService) : super(AuthState());

  Future<void> login(String email, String password) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final result = await _authService.login(email, password);
      if (result['data'] != null) {
        state = state.copyWith(
          isAuthenticated: true,
          user: result['data'],
          isLoading: false,
        );
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> logout() async {
    await _authService.logout();
    state = AuthState();
  }

  Future<void> loadCompanies() async {
    try {
      final companies = await _companyService.getMyCompanies();
      if (companies.isNotEmpty) {
        await selectCompany(companies.first['id']);
      }
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> selectCompany(String companyId) async {
    try {
      await _authService.selectCompany(companyId);
      state = state.copyWith(companyId: companyId, hasCompany: true);
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }
}

final authNotifierProvider =
    StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(
    ref.watch(authServiceProvider),
    ref.watch(companyServiceProvider),
  );
});

// Attendance State
class AttendanceState {
  final Map<String, dynamic>? todaySummary;
  final bool isPunchedIn;
  final DateTime? punchInTime;
  final bool isLoading;
  final String? error;

  AttendanceState({
    this.todaySummary,
    this.isPunchedIn = false,
    this.punchInTime,
    this.isLoading = false,
    this.error,
  });

  AttendanceState copyWith({
    Map<String, dynamic>? todaySummary,
    bool? isPunchedIn,
    DateTime? punchInTime,
    bool? isLoading,
    String? error,
  }) {
    return AttendanceState(
      todaySummary: todaySummary ?? this.todaySummary,
      isPunchedIn: isPunchedIn ?? this.isPunchedIn,
      punchInTime: punchInTime ?? this.punchInTime,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class AttendanceNotifier extends StateNotifier<AttendanceState> {
  final AttendanceService _attendanceService;

  AttendanceNotifier(this._attendanceService) : super(AttendanceState());

  Future<void> loadSummary() async {
    state = state.copyWith(isLoading: true);
    try {
      final summary = await _attendanceService.getSummary();
      state = state.copyWith(
        todaySummary: summary['data'],
        isPunchedIn: summary['data']?['punch_in_time'] != null,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> punchIn(double lat, double lng) async {
    state = state.copyWith(isLoading: true);
    try {
      final result =
          await _attendanceService.punchIn(latitude: lat, longitude: lng);
      state = state.copyWith(
        isPunchedIn: true,
        punchInTime: DateTime.now(),
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> punchOut(double lat, double lng) async {
    state = state.copyWith(isLoading: true);
    try {
      await _attendanceService.punchOut(latitude: lat, longitude: lng);
      state = state.copyWith(
        isPunchedIn: false,
        punchInTime: null,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }
}

final attendanceNotifierProvider =
    StateNotifierProvider<AttendanceNotifier, AttendanceState>((ref) {
  return AttendanceNotifier(ref.watch(attendanceServiceProvider));
});

// Leave State
class LeaveState {
  final List<Map<String, dynamic>> leaveTypes;
  final List<Map<String, dynamic>> myRequests;
  final List<Map<String, dynamic>> balances;
  final List<Map<String, dynamic>> pendingRequests;
  final bool isLoading;
  final String? error;

  LeaveState({
    this.leaveTypes = const [],
    this.myRequests = const [],
    this.balances = const [],
    this.pendingRequests = const [],
    this.isLoading = false,
    this.error,
  });

  LeaveState copyWith({
    List<Map<String, dynamic>>? leaveTypes,
    List<Map<String, dynamic>>? myRequests,
    List<Map<String, dynamic>>? balances,
    List<Map<String, dynamic>>? pendingRequests,
    bool? isLoading,
    String? error,
  }) {
    return LeaveState(
      leaveTypes: leaveTypes ?? this.leaveTypes,
      myRequests: myRequests ?? this.myRequests,
      balances: balances ?? this.balances,
      pendingRequests: pendingRequests ?? this.pendingRequests,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class LeaveNotifier extends StateNotifier<LeaveState> {
  final LeaveService _leaveService;

  LeaveNotifier(this._leaveService) : super(LeaveState());

  Future<void> loadAll() async {
    state = state.copyWith(isLoading: true);
    try {
      final results = await Future.wait([
        _leaveService.getLeaveTypes(),
        _leaveService.getMyLeaveRequests(),
        _leaveService.getLeaveBalances(),
      ]);
      state = state.copyWith(
        leaveTypes: results[0],
        myRequests: results[1],
        balances: results[2],
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> loadPending() async {
    try {
      final pending = await _leaveService.getPendingLeaves();
      state = state.copyWith(pendingRequests: pending);
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> createRequest({
    required String leaveTypeId,
    required String startDate,
    required String endDate,
    String? reason,
  }) async {
    state = state.copyWith(isLoading: true);
    try {
      await _leaveService.createLeaveRequest(
        leaveTypeId: leaveTypeId,
        startDate: startDate,
        endDate: endDate,
        reason: reason,
      );
      await loadAll();
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> approveLeave(String requestId) async {
    try {
      await _leaveService.approveLeave(requestId);
      await loadPending();
      await loadAll();
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> rejectLeave(String requestId, {String? reason}) async {
    try {
      await _leaveService.rejectLeave(requestId, reason: reason);
      await loadPending();
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }
}

final leaveNotifierProvider =
    StateNotifierProvider<LeaveNotifier, LeaveState>((ref) {
  return LeaveNotifier(ref.watch(leaveServiceProvider));
});

// Tasks State
class TasksState {
  final List<Map<String, dynamic>> myTasks;
  final List<Map<String, dynamic>> teamTasks;
  final bool isLoading;
  final String? error;

  TasksState({
    this.myTasks = const [],
    this.teamTasks = const [],
    this.isLoading = false,
    this.error,
  });

  TasksState copyWith({
    List<Map<String, dynamic>>? myTasks,
    List<Map<String, dynamic>>? teamTasks,
    bool? isLoading,
    String? error,
  }) {
    return TasksState(
      myTasks: myTasks ?? this.myTasks,
      teamTasks: teamTasks ?? this.teamTasks,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class TasksNotifier extends StateNotifier<TasksState> {
  final TaskService _taskService;

  TasksNotifier(this._taskService) : super(TasksState());

  Future<void> loadMyTasks() async {
    state = state.copyWith(isLoading: true);
    try {
      final tasks = await _taskService.getMyTasks();
      state = state.copyWith(myTasks: tasks, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> loadTeamTasks() async {
    try {
      final tasks = await _taskService.getTeamTasks();
      state = state.copyWith(teamTasks: tasks);
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> createTask({
    required String title,
    String? description,
    String? assigneeId,
    String? priority,
    String? deadline,
  }) async {
    state = state.copyWith(isLoading: true);
    try {
      await _taskService.createTask(
        title: title,
        description: description,
        assigneeId: assigneeId,
        priority: priority,
        deadline: deadline,
      );
      await loadMyTasks();
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> updateStatus(String id, String status) async {
    try {
      await _taskService.updateTaskStatus(id, status);
      await loadMyTasks();
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> deleteTask(String id) async {
    try {
      await _taskService.deleteTask(id);
      await loadMyTasks();
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> logTime(String taskId, double hours, {String? note}) async {
    try {
      await _taskService.logTime(taskId, hours, note: note);
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }
}

final tasksNotifierProvider =
    StateNotifierProvider<TasksNotifier, TasksState>((ref) {
  return TasksNotifier(ref.watch(taskServiceProvider));
});

// Location State
class LocationState {
  final List<Map<String, dynamic>> myLocations;
  final List<Map<String, dynamic>> activeLocations;
  final bool isLoading;
  final String? error;

  LocationState({
    this.myLocations = const [],
    this.activeLocations = const [],
    this.isLoading = false,
    this.error,
  });

  LocationState copyWith({
    List<Map<String, dynamic>>? myLocations,
    List<Map<String, dynamic>>? activeLocations,
    bool? isLoading,
    String? error,
  }) {
    return LocationState(
      myLocations: myLocations ?? this.myLocations,
      activeLocations: activeLocations ?? this.activeLocations,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class LocationNotifier extends StateNotifier<LocationState> {
  final LocationService _locationService;

  LocationNotifier(this._locationService) : super(LocationState());

  Future<void> pingLocation({
    required double latitude,
    required double longitude,
    double? accuracy,
    double? batteryLevel,
  }) async {
    state = state.copyWith(isLoading: true);
    try {
      await _locationService.pingLocation(
        latitude: latitude,
        longitude: longitude,
        accuracy: accuracy,
        batteryLevel: batteryLevel,
      );
      state = state.copyWith(isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> loadMyLocations({int? limit}) async {
    try {
      final locations = await _locationService.getMyLocation(limit: limit);
      state = state.copyWith(myLocations: locations);
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> loadActiveLocations() async {
    try {
      final locations = await _locationService.getActiveLocations();
      state = state.copyWith(activeLocations: locations);
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }
}

final locationNotifierProvider =
    StateNotifierProvider<LocationNotifier, LocationState>((ref) {
  return LocationNotifier(ref.watch(locationServiceProvider));
});

// Company Settings State
class SettingsState {
  final Map<String, dynamic>? settings;
  final List<Map<String, dynamic>> shifts;
  final List<Map<String, dynamic>> branches;
  final List<Map<String, dynamic>> orgTree;
  final List<Map<String, dynamic>> overtime;
  final bool isLoading;
  final String? error;

  SettingsState({
    this.settings,
    this.shifts = const [],
    this.branches = const [],
    this.orgTree = const [],
    this.overtime = const [],
    this.isLoading = false,
    this.error,
  });

  SettingsState copyWith({
    Map<String, dynamic>? settings,
    List<Map<String, dynamic>>? shifts,
    List<Map<String, dynamic>>? branches,
    List<Map<String, dynamic>>? orgTree,
    List<Map<String, dynamic>>? overtime,
    bool? isLoading,
    String? error,
  }) {
    return SettingsState(
      settings: settings ?? this.settings,
      shifts: shifts ?? this.shifts,
      branches: branches ?? this.branches,
      orgTree: orgTree ?? this.orgTree,
      overtime: overtime ?? this.overtime,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class SettingsNotifier extends StateNotifier<SettingsState> {
  final SettingsService _settingsService;
  final ShiftService _shiftService;
  final BranchService _branchService;
  final OrgService _orgService;
  final OvertimeService _overtimeService;

  SettingsNotifier(
    this._settingsService,
    this._shiftService,
    this._branchService,
    this._orgService,
    this._overtimeService,
  ) : super(SettingsState());

  Future<void> loadSettings() async {
    state = state.copyWith(isLoading: true);
    try {
      final settings = await _settingsService.getSettings();
      state = state.copyWith(settings: settings['data'], isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> updateSettings(Map<String, dynamic> updates) async {
    state = state.copyWith(isLoading: true);
    try {
      await _settingsService.updateSettings(updates);
      await loadSettings();
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> loadShifts() async {
    try {
      final shifts = await _shiftService.getShifts();
      state = state.copyWith(shifts: shifts);
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> createShift(Map<String, dynamic> data) async {
    state = state.copyWith(isLoading: true);
    try {
      await _shiftService.createShift(
        name: data['name'],
        code: data['code'],
        startTime: data['start_time'],
        endTime: data['end_time'],
        gracePeriodMinutes: data['grace_period_minutes'],
        color: data['color'],
        description: data['description'],
      );
      await loadShifts();
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> deleteShift(String id) async {
    try {
      await _shiftService.deleteShift(id);
      await loadShifts();
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> loadBranches() async {
    try {
      final branches = await _branchService.getBranches();
      state = state.copyWith(branches: branches);
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> createBranch(Map<String, dynamic> data) async {
    state = state.copyWith(isLoading: true);
    try {
      await _branchService.createBranch(
        name: data['name'],
        code: data['code'],
        address: data['address'],
        city: data['city'],
        state: data['state'],
        phone: data['phone'],
        radiusMeters: data['radius_meters']?.toDouble(),
        isHeadquarters: data['is_headquarters'],
      );
      await loadBranches();
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> deleteBranch(String id) async {
    try {
      await _branchService.deleteBranch(id);
      await loadBranches();
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> loadOrgTree() async {
    try {
      final org = await _orgService.getOrgTree();
      state = state.copyWith(orgTree: org);
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> loadOvertime({String? startDate, String? endDate}) async {
    try {
      final overtime = await _overtimeService.getOvertime(
          startDate: startDate, endDate: endDate);
      state = state.copyWith(overtime: overtime);
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> approveOvertime(String id) async {
    try {
      await _overtimeService.approveOvertime(id);
      await loadOvertime();
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> rejectOvertime(String id) async {
    try {
      await _overtimeService.rejectOvertime(id);
      await loadOvertime();
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }
}

final settingsNotifierProvider =
    StateNotifierProvider<SettingsNotifier, SettingsState>((ref) {
  return SettingsNotifier(
    ref.watch(settingsServiceProvider),
    ref.watch(shiftServiceProvider),
    ref.watch(branchServiceProvider),
    ref.watch(orgServiceProvider),
    ref.watch(overtimeServiceProvider),
  );
});

// Reports State
class ReportsState {
  final Map<String, dynamic>? summary;
  final List<Map<String, dynamic>> attendanceReport;
  final List<Map<String, dynamic>> leaveReport;
  final List<Map<String, dynamic>> payrollReport;
  final bool isLoading;
  final String? error;

  ReportsState({
    this.summary,
    this.attendanceReport = const [],
    this.leaveReport = const [],
    this.payrollReport = const [],
    this.isLoading = false,
    this.error,
  });

  ReportsState copyWith({
    Map<String, dynamic>? summary,
    List<Map<String, dynamic>>? attendanceReport,
    List<Map<String, dynamic>>? leaveReport,
    List<Map<String, dynamic>>? payrollReport,
    bool? isLoading,
    String? error,
  }) {
    return ReportsState(
      summary: summary ?? this.summary,
      attendanceReport: attendanceReport ?? this.attendanceReport,
      leaveReport: leaveReport ?? this.leaveReport,
      payrollReport: payrollReport ?? this.payrollReport,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class ReportsNotifier extends StateNotifier<ReportsState> {
  final ReportsService _reportsService;

  ReportsNotifier(this._reportsService) : super(ReportsState());

  Future<void> loadSummary() async {
    state = state.copyWith(isLoading: true);
    try {
      final summary = await _reportsService.getSummary();
      state = state.copyWith(summary: summary['data'], isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> loadAttendanceReport(
      {String? startDate, String? endDate}) async {
    try {
      final report = await _reportsService.getAttendanceReport(
          startDate: startDate, endDate: endDate);
      state = state.copyWith(attendanceReport: report);
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> loadLeaveReport({String? year}) async {
    try {
      final report = await _reportsService.getLeaveReport(year: year);
      state = state.copyWith(leaveReport: report);
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> loadPayrollReport({String? month}) async {
    try {
      final report = await _reportsService.getPayrollReport(month: month);
      state = state.copyWith(payrollReport: report);
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }
}

final reportsNotifierProvider =
    StateNotifierProvider<ReportsNotifier, ReportsState>((ref) {
  return ReportsNotifier(ref.watch(reportsServiceProvider));
});

// Projects State
class ProjectsState {
  final List<Map<String, dynamic>> projects;
  final bool isLoading;
  final String? error;

  ProjectsState({
    this.projects = const [],
    this.isLoading = false,
    this.error,
  });

  ProjectsState copyWith({
    List<Map<String, dynamic>>? projects,
    bool? isLoading,
    String? error,
  }) {
    return ProjectsState(
      projects: projects ?? this.projects,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class ProjectsNotifier extends StateNotifier<ProjectsState> {
  final ProjectService _projectService;

  ProjectsNotifier(this._projectService) : super(ProjectsState());

  Future<void> loadProjects() async {
    state = state.copyWith(isLoading: true);
    try {
      final projects = await _projectService.getProjects();
      state = state.copyWith(projects: projects, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> createProject(Map<String, dynamic> data) async {
    state = state.copyWith(isLoading: true);
    try {
      await _projectService.createProject(
        name: data['name'],
        description: data['description'],
        startDate: data['start_date'],
        endDate: data['end_date'],
        budget: data['budget']?.toDouble(),
      );
      await loadProjects();
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> deleteProject(String id) async {
    try {
      await _projectService.deleteProject(id);
      await loadProjects();
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }
}

final projectsNotifierProvider =
    StateNotifierProvider<ProjectsNotifier, ProjectsState>((ref) {
  return ProjectsNotifier(ref.watch(projectServiceProvider));
});

// Calendar State
class CalendarState {
  final List<Map<String, dynamic>> events;
  final List<Map<String, dynamic>> reminders;
  final bool isLoading;
  final String? error;

  CalendarState({
    this.events = const [],
    this.reminders = const [],
    this.isLoading = false,
    this.error,
  });

  CalendarState copyWith({
    List<Map<String, dynamic>>? events,
    List<Map<String, dynamic>>? reminders,
    bool? isLoading,
    String? error,
  }) {
    return CalendarState(
      events: events ?? this.events,
      reminders: reminders ?? this.reminders,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class CalendarNotifier extends StateNotifier<CalendarState> {
  final CalendarService _calendarService;

  CalendarNotifier(this._calendarService) : super(CalendarState());

  Future<void> loadEvents({String? startDate, String? endDate}) async {
    state = state.copyWith(isLoading: true);
    try {
      final events = await _calendarService.getEvents(
          startDate: startDate, endDate: endDate);
      state = state.copyWith(events: events, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> createEvent(Map<String, dynamic> data) async {
    state = state.copyWith(isLoading: true);
    try {
      await _calendarService.createEvent(
        title: data['title'],
        startDate: data['start_date'],
        endDate: data['end_date'],
        description: data['description'],
        eventType: data['event_type'],
        isAllDay: data['is_all_day'] ?? true,
        color: data['color'],
      );
      await loadEvents();
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> deleteEvent(String id) async {
    try {
      await _calendarService.deleteEvent(id);
      await loadEvents();
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> loadReminders() async {
    try {
      final reminders = await _calendarService.getReminders();
      state = state.copyWith(reminders: reminders);
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }
}

final calendarNotifierProvider =
    StateNotifierProvider<CalendarNotifier, CalendarState>((ref) {
  return CalendarNotifier(ref.watch(calendarServiceProvider));
});

// Payroll State
class PayrollState {
  final List<Map<String, dynamic>> ledger;
  final bool isLoading;
  final String? error;

  PayrollState({
    this.ledger = const [],
    this.isLoading = false,
    this.error,
  });

  PayrollState copyWith({
    List<Map<String, dynamic>>? ledger,
    bool? isLoading,
    String? error,
  }) {
    return PayrollState(
      ledger: ledger ?? this.ledger,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class PayrollNotifier extends StateNotifier<PayrollState> {
  final PayrollService _payrollService;

  PayrollNotifier(this._payrollService) : super(PayrollState());

  Future<void> loadLedger({String? month, String? employeeId}) async {
    state = state.copyWith(isLoading: true);
    try {
      final ledger =
          await _payrollService.getLedger(month: month, employeeId: employeeId);
      state = state.copyWith(ledger: ledger, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> createEntry(Map<String, dynamic> data) async {
    state = state.copyWith(isLoading: true);
    try {
      await _payrollService.createLedgerEntry(
        employeeId: data['employee_id'],
        payrollMonth: data['payroll_month'],
        entryType: data['entry_type'],
        description: data['description'],
        amount: data['amount'],
      );
      await loadLedger();
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> approveEntry(String id) async {
    try {
      await _payrollService.approveEntry(id);
      await loadLedger();
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> reverseEntry(String id, {String? reason}) async {
    try {
      await _payrollService.reverseEntry(id, reason: reason);
      await loadLedger();
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }
}

final payrollNotifierProvider =
    StateNotifierProvider<PayrollNotifier, PayrollState>((ref) {
  return PayrollNotifier(ref.watch(payrollServiceProvider));
});
