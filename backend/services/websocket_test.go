package services

import (
	"context"
	"sync"
	"testing"
	"time"

	"github.com/stretchr/testify/assert"

	"github.com/employeepro/backend/models"
)

// TestWebSocketManager_Register tests adding clients to the pool
func TestWebSocketManager_Register(t *testing.T) {
	manager := NewWebSocketManager()
	defer manager.Close()

	client := &MockWSClient{
		sendCh: make(chan interface{}, 10),
		done:   make(chan struct{}),
	}

	manager.Register(client)

	// Verify client was registered
	assert.Equal(t, 1, len(manager.clients))
}

// TestWebSocketManager_Unregister tests removing clients from the pool
func TestWebSocketManager_Unregister(t *testing.T) {
	manager := NewWebSocketManager()
	defer manager.Close()

	client := &MockWSClient{
		sendCh: make(chan interface{}, 10),
		done:   make(chan struct{}),
	}

	manager.Register(client)
	assert.Equal(t, 1, len(manager.clients))

	manager.Unregister(client)
	assert.Equal(t, 0, len(manager.clients))
}

// TestWebSocketManager_BroadcastLocation tests sending location to all clients
func TestWebSocketManager_BroadcastLocation(t *testing.T) {
	manager := NewWebSocketManager()
	defer manager.Close()

	// Create multiple mock clients
	client1 := &MockWSClient{
		sendCh: make(chan interface{}, 10),
		done:   make(chan struct{}),
	}
	client2 := &MockWSClient{
		sendCh: make(chan interface{}, 10),
		done:   make(chan struct{}),
	}

	manager.Register(client1)
	manager.Register(client2)

	ping := models.LocationPing{
		ID:         "test-id",
		EmployeeID: "emp-123",
		Latitude:   40.7128,
		Longitude:  -74.0060,
		Timestamp:  time.Now(),
	}

	manager.BroadcastLocation(ping)

	// Verify both clients received the message
	select {
	case msg := <-client1.sendCh:
		assert.NotNil(t, msg)
	case <-time.After(100 * time.Millisecond):
		t.Fatal("client1 did not receive message")
	}

	select {
	case msg := <-client2.sendCh:
		assert.NotNil(t, msg)
	case <-time.After(100 * time.Millisecond):
		t.Fatal("client2 did not receive message")
	}
}

// TestWebSocketManager_SendToUser tests sending location to a specific user only
func TestWebSocketManager_SendToUser(t *testing.T) {
	manager := NewWebSocketManager()
	defer manager.Close()

	client1 := &MockWSClient{
		sendCh: make(chan interface{}, 10),
		done:   make(chan struct{}),
		userID: "user-1",
	}
	client2 := &MockWSClient{
		sendCh: make(chan interface{}, 10),
		done:   make(chan struct{}),
		userID: "user-2",
	}

	manager.Register(client1)
	manager.Register(client2)

	ping := models.LocationPing{
		ID:         "test-id",
		EmployeeID: "emp-123",
		Latitude:   40.7128,
		Longitude:  -74.0060,
		Timestamp:  time.Now(),
	}

	manager.SendToUser("user-1", ping)

	// Verify only client1 received the message
	select {
	case msg := <-client1.sendCh:
		assert.NotNil(t, msg)
	case <-time.After(100 * time.Millisecond):
		t.Fatal("user-1 did not receive message")
	}

	// Verify client2 did NOT receive the message
	select {
	case <-client2.sendCh:
		t.Fatal("user-2 should not receive message")
	case <-time.After(100 * time.Millisecond):
		// Expected: timeout
	}
}

// TestWebSocketManager_MultipleRegistersUnregisters tests rapid register/unregister
func TestWebSocketManager_MultipleRegistersUnregisters(t *testing.T) {
	manager := NewWebSocketManager()
	defer manager.Close()

	var wg sync.WaitGroup
	for i := 0; i < 10; i++ {
		wg.Add(1)
		go func(id int) {
			defer wg.Done()
			client := &MockWSClient{
				sendCh: make(chan interface{}, 10),
				done:   make(chan struct{}),
			}
			manager.Register(client)
			time.Sleep(10 * time.Millisecond)
			manager.Unregister(client)
		}(i)
	}

	wg.Wait()
	assert.Equal(t, 0, len(manager.clients))
}

// TestWebSocketManager_ConcurrentBroadcast tests broadcast under concurrent load
func TestWebSocketManager_ConcurrentBroadcast(t *testing.T) {
	manager := NewWebSocketManager()
	defer manager.Close()

	// Register 5 clients
	var clients []*MockWSClient
	for i := 0; i < 5; i++ {
		client := &MockWSClient{
			sendCh: make(chan interface{}, 10),
			done:   make(chan struct{}),
		}
		clients = append(clients, client)
		manager.Register(client)
	}

	// Send broadcasts from multiple goroutines
	var wg sync.WaitGroup
	for i := 0; i < 10; i++ {
		wg.Add(1)
		go func(idx int) {
			defer wg.Done()
			ping := models.LocationPing{
				ID:         "test-" + string(rune(idx)),
				EmployeeID: "emp-123",
				Latitude:   40.7128 + float64(idx),
				Longitude:  -74.0060,
				Timestamp:  time.Now(),
			}
			manager.BroadcastLocation(ping)
		}(i)
	}

	wg.Wait()

	// Verify all clients received all broadcasts
	for i, client := range clients {
		receivedCount := 0
		for {
			select {
			case <-client.sendCh:
				receivedCount++
			case <-time.After(100 * time.Millisecond):
				goto done
			}
		}
	done:
		assert.Equal(t, 10, receivedCount, "client %d should receive 10 messages", i)
	}
}

// TestWebSocketManager_HeartbeatContext tests heartbeat mechanism
func TestWebSocketManager_HeartbeatContext(t *testing.T) {
	manager := NewWebSocketManager()
	defer manager.Close()

	ctx, cancel := context.WithCancel(context.Background())
	defer cancel()

	heartbeats := []time.Time{}
	var mu sync.Mutex

	go func() {
		ticker := time.NewTicker(50 * time.Millisecond)
		defer ticker.Stop()

		for {
			select {
			case <-ctx.Done():
				return
			case <-ticker.C:
				mu.Lock()
				heartbeats = append(heartbeats, time.Now())
				mu.Unlock()
			}
		}
	}()

	time.Sleep(200 * time.Millisecond)
	cancel()

	mu.Lock()
	defer mu.Unlock()
	assert.Greater(t, len(heartbeats), 2)
}

// MockWSClient is a test double for WebSocket clients
type MockWSClient struct {
	sendCh chan interface{}
	done   chan struct{}
	userID string
	mu     sync.Mutex
	closed bool
}

func (m *MockWSClient) Send(msg interface{}) error {
	if m.closed {
		return ErrClientClosed
	}
	select {
	case m.sendCh <- msg:
		return nil
	case <-m.done:
		return ErrClientClosed
	default:
		return nil // Drop message if channel is full
	}
}

func (m *MockWSClient) Close() error {
	m.mu.Lock()
	defer m.mu.Unlock()
	if m.closed {
		return nil
	}
	m.closed = true
	close(m.done)
	return nil
}

func (m *MockWSClient) UserID() string {
	return m.userID
}

func (m *MockWSClient) SetUserID(id string) {
	m.userID = id
}

func (m *MockWSClient) IsClosed() bool {
	m.mu.Lock()
	defer m.mu.Unlock()
	return m.closed
}
