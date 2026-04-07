package workers

import (
	"encoding/json"
	"testing"
	"time"

	"github.com/ThreeDotsLabs/watermill/message"
	"github.com/stretchr/testify/assert"
)

func TestAttendanceWorkerName(t *testing.T) {
	w := NewAttendanceWorker()
	assert.Equal(t, "attendance", w.Name())
}

func TestAttendanceWorkerHandle(t *testing.T) {
	w := NewAttendanceWorker()
	msg := message.NewMessage("test-uuid", []byte(`{}`))

	err := w.Handle(msg)
	assert.NoError(t, err)
}

func TestAttendanceWorkerHandleValidPayload(t *testing.T) {
	w := NewAttendanceWorker()

	payload := map[string]interface{}{
		"employee_id": "emp-001",
		"event_type":  "punch_in",
		"event_id":    "evt-123",
	}
	payloadBytes, _ := json.Marshal(payload)

	msg := message.NewMessage("test-uuid", payloadBytes)
	err := w.Handle(msg)

	assert.NoError(t, err)
}

func TestAttendanceWorkerHandlePunchOut(t *testing.T) {
	w := NewAttendanceWorker()

	payload := map[string]interface{}{
		"employee_id": "emp-002",
		"event_type":  "punch_out",
		"event_id":    "evt-456",
	}
	payloadBytes, _ := json.Marshal(payload)

	msg := message.NewMessage("test-uuid", payloadBytes)
	err := w.Handle(msg)

	assert.NoError(t, err)
}

func TestAttendanceWorkerHandleInvalidJSON(t *testing.T) {
	w := NewAttendanceWorker()
	msg := message.NewMessage("test-uuid", []byte(`invalid json`))

	err := w.Handle(msg)
	assert.Error(t, err)
}

func TestAttendanceWorkerHandleEmptyPayload(t *testing.T) {
	w := NewAttendanceWorker()
	msg := message.NewMessage("test-uuid", []byte{})

	err := w.Handle(msg)
	assert.Error(t, err)
}

func TestAttendanceWorkerHandleMissingFields(t *testing.T) {
	w := NewAttendanceWorker()

	payload := map[string]interface{}{}
	payloadBytes, _ := json.Marshal(payload)

	msg := message.NewMessage("test-uuid", payloadBytes)
	err := w.Handle(msg)

	assert.NoError(t, err)
}

func TestAttendanceWorkerHandleMultipleEventTypes(t *testing.T) {
	w := NewAttendanceWorker()

	testCases := []struct {
		name      string
		eventType string
	}{
		{"punch_in", "punch_in"},
		{"punch_out", "punch_out"},
		{"unknown", "unknown"},
		{"", ""},
	}

	for _, tc := range testCases {
		t.Run(tc.name, func(t *testing.T) {
			payload := map[string]interface{}{
				"employee_id": "emp-001",
				"event_type":  tc.eventType,
				"event_id":    "evt-001",
			}
			payloadBytes, _ := json.Marshal(payload)

			msg := message.NewMessage("test-uuid", payloadBytes)
			err := w.Handle(msg)

			assert.NoError(t, err)
		})
	}
}

func TestAttendanceWorkerHandleNilPayload(t *testing.T) {
	w := NewAttendanceWorker()
	msg := message.NewMessage("test-uuid", nil)

	err := w.Handle(msg)
	assert.Error(t, err)
}

func TestAttendanceWorkerHandleConcurrent(t *testing.T) {
	w := NewAttendanceWorker()

	numMessages := 100
	done := make(chan struct{})

	go func() {
		for i := 0; i < numMessages; i++ {
			payload := map[string]interface{}{
				"employee_id": "emp-001",
				"event_type":  "punch_in",
				"event_id":    "evt-001",
			}
			payloadBytes, _ := json.Marshal(payload)

			msg := message.NewMessage("test-uuid", payloadBytes)
			w.Handle(msg)
		}
		close(done)
	}()

	select {
	case <-done:
	case <-time.After(5 * time.Second):
		t.Fatal("timeout waiting for concurrent messages to complete")
	}
}

func TestAttendanceWorkerHandleRealisticPayload(t *testing.T) {
	w := NewAttendanceWorker()

	payload := map[string]interface{}{
		"employee_id": "emp-5f9a3b2c-1234-5678-9abc-def012345678",
		"company_id":  "comp-5f9a3b2c-1234-5678-9abc-def012345678",
		"event_type":  "punch_in",
		"event_id":    "evt-5f9a3b2c-1234-5678-9abc-def012345678",
		"timestamp":   time.Now().Unix(),
		"location":    map[string]float64{"lat": 40.7128, "lng": -74.0060},
		"device_info": "iPhone 14 Pro",
		"accuracy":    10.5,
	}
	payloadBytes, _ := json.Marshal(payload)

	msg := message.NewMessage("test-uuid", payloadBytes)
	err := w.Handle(msg)

	assert.NoError(t, err)
}
