package v1

import (
	"context"
	"sync"

	"github.com/gofiber/websocket/v2"
	"go.uber.org/zap"

	"github.com/employeepro/backend/constants"
	"github.com/employeepro/backend/models"
	"github.com/employeepro/backend/services"
)

type WebSocketController struct {
	wsManager       *services.WebSocketManager
	locationService *services.LocationService
	userModel       *models.UserModel
	branchModel     *models.BranchModel
	logger          *zap.Logger
}

func NewWebSocketController(wsManager *services.WebSocketManager, locationService *services.LocationService, userModel *models.UserModel, branchModel *models.BranchModel, logger *zap.Logger) *WebSocketController {
	return &WebSocketController{
		wsManager:       wsManager,
		locationService: locationService,
		userModel:       userModel,
		branchModel:     branchModel,
		logger:          logger,
	}
}

// FiberWSClient wraps fiber websocket for the WSClient interface
type FiberWSClient struct {
	conn   *websocket.Conn
	userID string
	mu     sync.Mutex
	closed bool
	logger *zap.Logger
}

func (f *FiberWSClient) Send(msg interface{}) error {
	f.mu.Lock()
	defer f.mu.Unlock()
	if f.closed {
		return services.ErrClientClosed
	}
	return f.conn.WriteJSON(msg)
}

func (f *FiberWSClient) Close() error {
	f.mu.Lock()
	defer f.mu.Unlock()
	if f.closed {
		return nil
	}
	f.closed = true
	return f.conn.Close()
}

func (f *FiberWSClient) UserID() string {
	return f.userID
}

func (f *FiberWSClient) SetUserID(id string) {
	f.userID = id
}

func (f *FiberWSClient) IsClosed() bool {
	f.mu.Lock()
	defer f.mu.Unlock()
	return f.closed
}

// HandleLocationStream handles WebSocket connections for real-time location updates
func (ctrl *WebSocketController) HandleLocationStream(c *websocket.Conn) {
	userID := c.Locals(constants.ContextUid).(string)
	companyID := c.Locals(constants.ContextCompanyId).(string)

	ctrl.logger.Info("WebSocket connection established", zap.String("user_id", userID), zap.String("company_id", companyID))

	// Create a WebSocket client wrapper
	client := &FiberWSClient{
		conn:   c,
		userID: userID,
		logger: ctrl.logger,
	}

	// Register client with the manager
	ctrl.wsManager.Register(client)
	defer ctrl.wsManager.Unregister(client)

	// Listen for incoming messages from client (e.g., location updates)
	for {
		var msg map[string]interface{}
		if err := c.ReadJSON(&msg); err != nil {
			if websocket.IsUnexpectedCloseError(err, 1000, 1001) {
				ctrl.logger.Error("WebSocket error", zap.Error(err))
			}
			break
		}

		// Process message type
		msgType, ok := msg["type"].(string)
		if !ok {
			continue
		}

		switch msgType {
		case "location_update":
			// Broadcast location update to relevant users
			ctrl.handleLocationUpdate(userID, companyID, msg)
		case "ping":
			// Respond with pong to keep connection alive
			if err := c.WriteJSON(map[string]string{"type": "pong"}); err != nil {
				ctrl.logger.Error("Failed to send pong", zap.Error(err))
				return
			}
		}
	}
}

// handleLocationUpdate processes location updates from clients
func (ctrl *WebSocketController) handleLocationUpdate(userID, companyID string, msg map[string]interface{}) {
	// Extract coordinates from message
	latitude, ok := msg["latitude"].(float64)
	if !ok {
		return
	}

	longitude, ok := msg["longitude"].(float64)
	if !ok {
		return
	}

	// Record the location (use background context since we're in a goroutine)
	ping := models.LocationPing{
		EmployeeID: userID,
		Latitude:   latitude,
		Longitude:  longitude,
	}

	recordedPing, err := ctrl.locationService.RecordLocation(context.TODO(), ping, companyID)
	if err != nil {
		ctrl.logger.Error("Failed to record location", zap.Error(err))
		return
	}

	// Broadcast to all connected users (managers see all, employees see team)
	ctrl.wsManager.BroadcastLocation(recordedPing)
}
