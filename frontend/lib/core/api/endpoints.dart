class ApiEndpoints {
  static const String login = '/login';
  static const String register = '/register';
  static const String selectCompany = '/select-company';
  static const String punchIn = '/attendance/punch-in';
  static const String punchOut = '/attendance/punch-out';
  static const String attendanceSummary = '/attendance/summary';
  static const String leaveTypes = '/leaves/types';
  static const String leaveRequest = '/leaves/request';
  static const String myLeaveRequests = '/leaves/my-requests';
  static const String leaveBalances = '/leaves/balances';
  static const String cancelLeave = '/leaves/cancel';
  static const String pendingLeaves = '/leaves/pending';
  static const String approveLeave = '/leaves/approve';
  static const String rejectLeave = '/leaves/reject';
  static const String tasks = '/tasks';
  static const String myTasks = '/tasks/my';
  static const String teamTasks = '/tasks/team';
  static const String payrollLedger = '/payroll/ledger';
  static const String locationPing = '/location/ping';
  static const String locationMy = '/location/my';
  static const String activeLocations = '/location/active';

  static const String companies = '/companies';
  static const String myCompanies = '/companies/my';
  static const String companyMembers = '/companies/members';

  static const String employeeImportTemplate = '/employees/import/template';
  static const String employeeImportPreview = '/employees/import/preview';
  static const String employeeImportExecute = '/employees/import/execute';

  static const String calendarEvents = '/calendar/events';
  static const String calendarReminders = '/calendar/reminders';

  static const String reportSummary = '/reports/summary';
  static const String reportAttendance = '/reports/attendance';
  static const String reportLeave = '/reports/leave';
  static const String reportPayroll = '/reports/payroll';

  static const String passwordResetRequest = '/password/reset/request';
  static const String passwordResetConfirm = '/password/reset/confirm';

  static const String settings = '/settings';
  static const String shifts = '/shifts';
  static const String branches = '/branches';
  static const String orgTree = '/org/tree';
  static const String overtime = '/overtime';
}
