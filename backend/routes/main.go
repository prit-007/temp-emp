package routes

import (
	"github.com/doug-martin/goqu/v9"
	"github.com/employeepro/backend/config"
	controller "github.com/employeepro/backend/controllers/api/v1"
	"github.com/employeepro/backend/middlewares"
	"github.com/employeepro/backend/models"
	"github.com/employeepro/backend/pkg/events"
	"github.com/employeepro/backend/pkg/watermill"
	"github.com/employeepro/backend/services"
	"github.com/gofiber/fiber/v2"
	"github.com/gofiber/websocket/v2"
	"github.com/redis/go-redis/v9"
	"go.uber.org/zap"
)

func Setup(app *fiber.App, goqu *goqu.Database, logger *zap.Logger, config config.AppConfig, events *events.Events, pub *watermill.WatermillPublisher) error {
	app.Use(middlewares.PanicRecovery(logger))
	app.Use(middlewares.LogHandler(logger))

	// Initialize WebSocket manager
	wsManager := services.NewWebSocketManager()

	router := app.Group("/api")
	v1 := router.Group("/v1")

	mw := middlewares.NewMiddleware(config, logger)

	err := setupAuthController(v1, goqu, logger, mw, config)
	if err != nil {
		return err
	}

	err = setupCompanyController(v1, goqu, logger, mw)
	if err != nil {
		return err
	}

	err = setupAttendanceController(v1, goqu, logger, mw, config, events)
	if err != nil {
		return err
	}

	err = setupPayrollController(v1, goqu, logger, mw)
	if err != nil {
		return err
	}

	err = setupLeaveController(v1, goqu, logger, mw, events)
	if err != nil {
		return err
	}

	err = setupTaskController(v1, goqu, logger, mw)
	if err != nil {
		return err
	}

	err = setupLocationController(v1, goqu, logger, mw, wsManager)
	if err != nil {
		return err
	}

	err = setupEmployeeImportController(v1, goqu, logger, mw)
	if err != nil {
		return err
	}

	err = setupPasswordResetController(v1, goqu, logger)
	if err != nil {
		return err
	}

	err = setupCalendarController(v1, goqu, logger, mw)
	if err != nil {
		return err
	}

	err = setupReportController(v1, goqu, logger, mw)
	if err != nil {
		return err
	}

	err = setupProjectController(v1, goqu, logger, mw)
	if err != nil {
		return err
	}

	err = setupCompanySettingsController(v1, goqu, logger, mw)
	if err != nil {
		return err
	}

	err = healthCheckController(app, goqu, logger)
	if err != nil {
		return err
	}

	return nil
}

func setupAuthController(v1 fiber.Router, goqu *goqu.Database, logger *zap.Logger, mw middlewares.Middleware, config config.AppConfig) error {
	authController, err := controller.NewAuthController(goqu, logger, config)
	if err != nil {
		return err
	}
	v1.Post("/login", authController.DoAuth)
	v1.Post("/register", authController.Register)
	v1.Post("/select-company", mw.Authenticated, authController.SelectCompany)
	return nil
}

func setupCompanyController(v1 fiber.Router, goqu *goqu.Database, logger *zap.Logger, mw middlewares.Middleware) error {
	companyController, err := controller.NewCompanyController(goqu, logger)
	if err != nil {
		return err
	}

	companyRouter := v1.Group("/companies")
	companyRouter.Post("/", mw.Authenticated, companyController.CreateCompany)
	companyRouter.Get("/my", mw.Authenticated, companyController.GetMyCompanies)
	companyRouter.Get("/slug/:slug", mw.Authenticated, companyController.GetCompanyBySlug)
	companyRouter.Get("/:companyId", mw.Authenticated, companyController.GetCompany)
	companyRouter.Get("/:companyId/members", mw.Authenticated, companyController.GetMembers)
	companyRouter.Post("/:companyId/members", mw.Authenticated, mw.RequireAdmin(), companyController.AddMember)
	companyRouter.Delete("/:companyId/members/:employeeId", mw.Authenticated, mw.RequireAdmin(), companyController.RemoveMember)
	return nil
}

func setupAttendanceController(v1 fiber.Router, goqu *goqu.Database, logger *zap.Logger, mw middlewares.Middleware, config config.AppConfig, events *events.Events) error {
	redisClient := redis.NewClient(&redis.Options{
		Addr: config.MQ.RedisHost,
	})

	attendanceController, err := controller.NewAttendanceController(goqu, logger, redisClient, events)
	if err != nil {
		return err
	}

	attendanceRouter := v1.Group("/attendance")
	attendanceRouter.Post("/punch-in", mw.Authenticated, mw.RequireCompany, attendanceController.PunchIn)
	attendanceRouter.Post("/punch-out", mw.Authenticated, mw.RequireCompany, attendanceController.PunchOut)
	attendanceRouter.Get("/summary", mw.Authenticated, mw.RequireCompany, attendanceController.GetSummary)
	return nil
}

func setupPayrollController(v1 fiber.Router, goqu *goqu.Database, logger *zap.Logger, mw middlewares.Middleware) error {
	payrollController, err := controller.NewPayrollController(goqu, logger)
	if err != nil {
		return err
	}

	payrollRouter := v1.Group("/payroll")
	payrollRouter.Get("/ledger", mw.Authenticated, mw.RequireCompany, payrollController.GetLedger)
	payrollRouter.Post("/ledger", mw.Authenticated, mw.RequireCompany, mw.RequireAdmin(), payrollController.CreateEntry)
	payrollRouter.Post("/approve", mw.Authenticated, mw.RequireCompany, mw.RequireAdmin(), payrollController.ApproveEntry)
	payrollRouter.Post("/reverse", mw.Authenticated, mw.RequireCompany, mw.RequireAdmin(), payrollController.ReverseEntry)
	return nil
}

func setupLeaveController(v1 fiber.Router, goqu *goqu.Database, logger *zap.Logger, mw middlewares.Middleware, events *events.Events) error {
	leaveController, err := controller.NewLeaveController(goqu, logger, events)
	if err != nil {
		return err
	}

	leaveTypeController, err := controller.NewLeaveTypeController(goqu, logger)
	if err != nil {
		return err
	}

	leaveRouter := v1.Group("/leaves")
	leaveRouter.Get("/types", mw.Authenticated, mw.RequireCompany, leaveTypeController.GetLeaveTypes)
	leaveRouter.Post("/types", mw.Authenticated, mw.RequireCompany, mw.RequireAdmin(), leaveTypeController.CreateLeaveType)
	leaveRouter.Patch("/types/:id", mw.Authenticated, mw.RequireCompany, mw.RequireAdmin(), leaveTypeController.UpdateLeaveType)
	leaveRouter.Delete("/types/:id", mw.Authenticated, mw.RequireCompany, mw.RequireAdmin(), leaveTypeController.DeleteLeaveType)
	leaveRouter.Post("/request", mw.Authenticated, mw.RequireCompany, leaveController.CreateLeaveRequest)
	leaveRouter.Get("/my-requests", mw.Authenticated, mw.RequireCompany, leaveController.GetMyLeaveRequests)
	leaveRouter.Get("/balances", mw.Authenticated, mw.RequireCompany, leaveController.GetLeaveBalances)
	leaveRouter.Post("/cancel", mw.Authenticated, mw.RequireCompany, leaveController.CancelLeaveRequest)
	leaveRouter.Get("/pending", mw.Authenticated, mw.RequireCompany, mw.RequireManager(), leaveController.GetPendingForManager)
	leaveRouter.Post("/approve", mw.Authenticated, mw.RequireCompany, mw.RequireManager(), leaveController.ApproveLeaveRequest)
	leaveRouter.Post("/reject", mw.Authenticated, mw.RequireCompany, mw.RequireManager(), leaveController.RejectLeaveRequest)
	return nil
}

func setupTaskController(v1 fiber.Router, goqu *goqu.Database, logger *zap.Logger, mw middlewares.Middleware) error {
	taskController, err := controller.NewTaskController(goqu, logger)
	if err != nil {
		return err
	}

	taskRouter := v1.Group("/tasks")
	taskRouter.Post("/", mw.Authenticated, mw.RequireCompany, taskController.CreateTask)
	taskRouter.Get("/my", mw.Authenticated, mw.RequireCompany, taskController.GetMyTasks)
	taskRouter.Get("/team", mw.Authenticated, mw.RequireCompany, mw.RequireManager(), taskController.GetTeamTasks)
	taskRouter.Get("/:id", mw.Authenticated, mw.RequireCompany, taskController.GetTask)
	taskRouter.Patch("/:id/status", mw.Authenticated, mw.RequireCompany, taskController.UpdateTaskStatus)
	taskRouter.Patch("/:id", mw.Authenticated, mw.RequireCompany, taskController.UpdateTask)
	taskRouter.Delete("/:id", mw.Authenticated, mw.RequireCompany, taskController.DeleteTask)
	taskRouter.Post("/:id/time", mw.Authenticated, mw.RequireCompany, taskController.LogTime)
	return nil
}

func setupLocationController(v1 fiber.Router, goqu *goqu.Database, logger *zap.Logger, mw middlewares.Middleware, wsManager *services.WebSocketManager) error {
	locationController, err := controller.NewLocationController(goqu, logger)
	if err != nil {
		return err
	}

	locationRouter := v1.Group("/location")
	locationRouter.Post("/ping", mw.Authenticated, mw.RequireCompany, locationController.PingLocation)
	locationRouter.Get("/my", mw.Authenticated, mw.RequireCompany, locationController.GetMyLocation)
	locationRouter.Post("/active", mw.Authenticated, mw.RequireCompany, locationController.GetActiveLocations)
	locationRouter.Get("/history/:id", mw.Authenticated, mw.RequireCompany, locationController.GetLocationHistory)

	// Setup WebSocket endpoint for real-time location streaming
	locationModel, err := models.InitLocationModel(goqu)
	if err != nil {
		return err
	}

	branchModel, err := models.InitBranchModel(goqu)
	if err != nil {
		return err
	}

	userModel, err := models.InitUserModel(goqu)
	if err != nil {
		return err
	}

	locationSvc := services.NewLocationService(&locationModel, &branchModel, &userModel, goqu)
	wsController := controller.NewWebSocketController(wsManager, locationSvc, &userModel, &branchModel, logger)

	// WebSocket route with authentication and company requirement
	locationRouter.Get("/ws", websocket.New(wsController.HandleLocationStream), mw.Authenticated, mw.RequireCompany)

	return nil
}

func healthCheckController(app *fiber.App, goqu *goqu.Database, logger *zap.Logger) error {
	healthz := app.Group("/healthz")
	healthz.Get("/", func(c *fiber.Ctx) error {
		return c.JSON(fiber.Map{"status": "ok"})
	})
	return nil
}

func setupEmployeeImportController(v1 fiber.Router, goqu *goqu.Database, logger *zap.Logger, mw middlewares.Middleware) error {
	importController, err := controller.NewEmployeeImportController(goqu, logger)
	if err != nil {
		return err
	}

	importRouter := v1.Group("/employees/import")
	importRouter.Get("/template", mw.Authenticated, mw.RequireCompany, mw.RequireAdmin(), importController.GetTemplate)
	importRouter.Post("/preview", mw.Authenticated, mw.RequireCompany, mw.RequireAdmin(), importController.PreviewImport)
	importRouter.Post("/execute", mw.Authenticated, mw.RequireCompany, mw.RequireAdmin(), importController.ExecuteImport)
	return nil
}

func setupPasswordResetController(v1 fiber.Router, goqu *goqu.Database, logger *zap.Logger) error {
	resetController, err := controller.NewPasswordResetController(goqu, logger)
	if err != nil {
		return err
	}

	v1.Post("/password/reset/request", resetController.RequestReset)
	v1.Post("/password/reset/confirm", resetController.ResetPassword)
	return nil
}

func setupCalendarController(v1 fiber.Router, goqu *goqu.Database, logger *zap.Logger, mw middlewares.Middleware) error {
	calendarController, err := controller.NewCalendarController(goqu, logger)
	if err != nil {
		return err
	}

	calendarRouter := v1.Group("/calendar")
	calendarRouter.Get("/events", mw.Authenticated, mw.RequireCompany, calendarController.GetEvents)
	calendarRouter.Post("/events", mw.Authenticated, mw.RequireCompany, mw.RequireAdmin(), calendarController.CreateEvent)
	calendarRouter.Patch("/events/:id", mw.Authenticated, mw.RequireCompany, mw.RequireAdmin(), calendarController.UpdateEvent)
	calendarRouter.Delete("/events/:id", mw.Authenticated, mw.RequireCompany, mw.RequireAdmin(), calendarController.DeleteEvent)
	calendarRouter.Get("/reminders", mw.Authenticated, calendarController.GetReminders)
	calendarRouter.Post("/reminders", mw.Authenticated, calendarController.CreateReminder)
	calendarRouter.Patch("/reminders/:id/read", mw.Authenticated, calendarController.MarkReminderRead)
	return nil
}

func setupReportController(v1 fiber.Router, goqu *goqu.Database, logger *zap.Logger, mw middlewares.Middleware) error {
	reportController, err := controller.NewReportController(goqu, logger)
	if err != nil {
		return err
	}

	reportRouter := v1.Group("/reports")
	reportRouter.Get("/summary", mw.Authenticated, mw.RequireCompany, reportController.GetCompanySummary)
	reportRouter.Get("/attendance", mw.Authenticated, mw.RequireCompany, mw.RequireAdmin(), reportController.GetAttendanceReport)
	reportRouter.Get("/leave", mw.Authenticated, mw.RequireCompany, mw.RequireAdmin(), reportController.GetLeaveReport)
	reportRouter.Get("/payroll", mw.Authenticated, mw.RequireCompany, mw.RequireAdmin(), reportController.GetPayrollReport)
	return nil
}

func setupProjectController(v1 fiber.Router, goqu *goqu.Database, logger *zap.Logger, mw middlewares.Middleware) error {
	projectController, err := controller.NewProjectController(goqu, logger)
	if err != nil {
		return err
	}

	projectRouter := v1.Group("/projects")
	projectRouter.Get("/", mw.Authenticated, mw.RequireCompany, projectController.GetProjects)
	projectRouter.Post("/", mw.Authenticated, mw.RequireCompany, mw.RequireAdmin(), projectController.CreateProject)
	projectRouter.Patch("/:id", mw.Authenticated, mw.RequireCompany, projectController.UpdateProject)
	projectRouter.Delete("/:id", mw.Authenticated, mw.RequireCompany, mw.RequireAdmin(), projectController.DeleteProject)
	projectRouter.Get("/:id/members", mw.Authenticated, mw.RequireCompany, projectController.GetMembers)
	projectRouter.Post("/:id/members", mw.Authenticated, mw.RequireCompany, projectController.AddMember)
	projectRouter.Delete("/:id/members/:employeeId", mw.Authenticated, mw.RequireCompany, projectController.RemoveMember)
	return nil
}

func setupCompanySettingsController(v1 fiber.Router, goqu *goqu.Database, logger *zap.Logger, mw middlewares.Middleware) error {
	settingsController, err := controller.NewCompanySettingsController(goqu, logger)
	if err != nil {
		return err
	}

	settingsRouter := v1.Group("/settings")
	settingsRouter.Get("/", mw.Authenticated, mw.RequireCompany, settingsController.GetSettings)
	settingsRouter.Patch("/", mw.Authenticated, mw.RequireCompany, mw.RequireAdmin(), settingsController.UpdateSettings)
	settingsRouter.Get("/industry/:industry", mw.Authenticated, settingsController.GetIndustryDefaults)

	shiftRouter := v1.Group("/shifts")
	shiftRouter.Get("/", mw.Authenticated, mw.RequireCompany, settingsController.GetShifts)
	shiftRouter.Post("/", mw.Authenticated, mw.RequireCompany, mw.RequireAdmin(), settingsController.CreateShift)
	shiftRouter.Patch("/:id", mw.Authenticated, mw.RequireCompany, mw.RequireAdmin(), settingsController.UpdateShift)
	shiftRouter.Delete("/:id", mw.Authenticated, mw.RequireCompany, mw.RequireAdmin(), settingsController.DeleteShift)

	overtimeRouter := v1.Group("/overtime")
	overtimeRouter.Get("/", mw.Authenticated, mw.RequireCompany, settingsController.GetOvertime)
	overtimeRouter.Post("/", mw.Authenticated, mw.RequireCompany, settingsController.CreateOvertime)
	overtimeRouter.Post("/:id/approve", mw.Authenticated, mw.RequireCompany, mw.RequireManager(), settingsController.ApproveOvertime)
	overtimeRouter.Post("/:id/reject", mw.Authenticated, mw.RequireCompany, mw.RequireManager(), settingsController.RejectOvertime)

	branchRouter := v1.Group("/branches")
	branchRouter.Get("/", mw.Authenticated, mw.RequireCompany, settingsController.GetBranches)
	branchRouter.Post("/", mw.Authenticated, mw.RequireCompany, mw.RequireAdmin(), settingsController.CreateBranch)
	branchRouter.Patch("/:id", mw.Authenticated, mw.RequireCompany, mw.RequireAdmin(), settingsController.UpdateBranch)
	branchRouter.Delete("/:id", mw.Authenticated, mw.RequireCompany, mw.RequireAdmin(), settingsController.DeleteBranch)

	orgRouter := v1.Group("/org")
	orgRouter.Get("/tree", mw.Authenticated, mw.RequireCompany, settingsController.GetOrgTree)
	orgRouter.Post("/", mw.Authenticated, mw.RequireCompany, mw.RequireAdmin(), settingsController.CreateOrgUnit)
	orgRouter.Patch("/:id", mw.Authenticated, mw.RequireCompany, mw.RequireAdmin(), settingsController.UpdateOrgUnit)
	orgRouter.Delete("/:id", mw.Authenticated, mw.RequireCompany, mw.RequireAdmin(), settingsController.DeleteOrgUnit)

	return nil
}
