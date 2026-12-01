package services

import (
	"errors"
	"sync"

	"github.com/employeepro/backend/models"
)

var (
	ErrClientClosed = errors.New("client connection closed")
	ErrInvalidInput = errors.New("invalid input")
)

// WSClient interface defines methods for WebSocket clients
type WSClient interface {
	Send(msg interface{}) error
	Close() error
	UserID() string
	SetUserID(id string)
	IsClosed() bool
}

// WebSocketManager manages all active WebSocket connections
type WebSocketManager struct {
	clients map[WSClient]bool
	mu      sync.RWMutex
	done    chan struct{}
}

// NewWebSocketManager creates a new WebSocket connection manager
func NewWebSocketManager() *WebSocketManager {
	return &WebSocketManager{
		clients: make(map[WSClient]bool),
		done:    make(chan struct{}),
	}
}

// Register adds a new client to the pool
func (m *WebSocketManager) Register(client WSClient) {
	m.mu.Lock()
	defer m.mu.Unlock()
	m.clients[client] = true
}

// Unregister removes a client from the pool
func (m *WebSocketManager) Unregister(client WSClient) {
	m.mu.Lock()
	defer m.mu.Unlock()
	delete(m.clients, client)
	_ = client.Close()
}

// BroadcastLocation sends a location update to all connected clients
func (m *WebSocketManager) BroadcastLocation(ping models.LocationPing) {
	m.mu.RLock()
	defer m.mu.RUnlock()

	msg := map[string]interface{}{
		"type":        "location_update",
		"employee_id": ping.EmployeeID,
		"latitude":    ping.Latitude,
		"longitude":   ping.Longitude,
		"accuracy":    ping.Accuracy,
		"timestamp":   ping.Timestamp,
	}

	for client := range m.clients {
		go func(c WSClient) {
			if err := c.Send(msg); err != nil {
				m.Unregister(c)
			}
		}(client)
	}
}

// SendToUser sends a location update to a specific user
func (m *WebSocketManager) SendToUser(userID string, ping models.LocationPing) {
	m.mu.RLock()
	defer m.mu.RUnlock()

	msg := map[string]interface{}{
		"type":        "location_update",
		"employee_id": ping.EmployeeID,
		"latitude":    ping.Latitude,
		"longitude":   ping.Longitude,
		"accuracy":    ping.Accuracy,
		"timestamp":   ping.Timestamp,
	}

	for client := range m.clients {
		if client.UserID() == userID {
			go func(c WSClient) {
				if err := c.Send(msg); err != nil {
					m.Unregister(c)
				}
			}(client)
		}
	}
}

// SendToUsers sends a location update to multiple users
func (m *WebSocketManager) SendToUsers(userIDs []string, ping models.LocationPing) {
	m.mu.RLock()
	defer m.mu.RUnlock()

	userIDSet := make(map[string]bool)
	for _, id := range userIDs {
		userIDSet[id] = true
	}

	msg := map[string]interface{}{
		"type":        "location_update",
		"employee_id": ping.EmployeeID,
		"latitude":    ping.Latitude,
		"longitude":   ping.Longitude,
		"accuracy":    ping.Accuracy,
		"timestamp":   ping.Timestamp,
	}

	for client := range m.clients {
		if userIDSet[client.UserID()] {
			go func(c WSClient) {
				if err := c.Send(msg); err != nil {
					m.Unregister(c)
				}
			}(client)
		}
	}
}

// GetClientCount returns the number of connected clients
func (m *WebSocketManager) GetClientCount() int {
	m.mu.RLock()
	defer m.mu.RUnlock()
	return len(m.clients)
}

// Close closes all connections and shuts down the manager
func (m *WebSocketManager) Close() error {
	m.mu.Lock()
	defer m.mu.Unlock()

	for client := range m.clients {
		_ = client.Close()
	}
	m.clients = make(map[WSClient]bool)
	close(m.done)
	return nil
}

// GetOnlineUserIDs returns list of all currently online user IDs
func (m *WebSocketManager) GetOnlineUserIDs() []string {
	m.mu.RLock()
	defer m.mu.RUnlock()

	var userIDs []string
	seen := make(map[string]bool)

	for client := range m.clients {
		userID := client.UserID()
		if userID != "" && !seen[userID] {
			userIDs = append(userIDs, userID)
			seen[userID] = true
		}
	}

	return userIDs
}

// IsUserOnline checks if a specific user is connected
func (m *WebSocketManager) IsUserOnline(userID string) bool {
	m.mu.RLock()
	defer m.mu.RUnlock()

	for client := range m.clients {
		if client.UserID() == userID {
			return true
		}
	}
	return false
}
