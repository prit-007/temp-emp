package workers

import (
	"context"
	"encoding/json"
	"sync"
	"sync/atomic"
	"testing"
	"time"

	"github.com/ThreeDotsLabs/watermill/message"
	"github.com/stretchr/testify/assert"
	"go.uber.org/zap/zaptest"

	"github.com/employeepro/backend/config"
)

type mockWorker struct {
	handleFunc  func(msg *message.Message) error
	name        string
	handleCount int32
}

func (w *mockWorker) Handle(msg *message.Message) error {
	atomic.AddInt32(&w.handleCount, 1)
	if w.handleFunc != nil {
		return w.handleFunc(msg)
	}
	return nil
}

func (w *mockWorker) Name() string {
	return w.name
}

type mockPublisher struct {
	publishedMessages []*message.Message
	mu                sync.Mutex
}

func (m *mockPublisher) Publish(topic string, msgs ...*message.Message) error {
	m.mu.Lock()
	defer m.mu.Unlock()
	m.publishedMessages = append(m.publishedMessages, msgs...)
	return nil
}

func (m *mockPublisher) Close() error {
	return nil
}

type mockSubscriber struct {
	messages  chan *message.Message
	closeChan chan struct{}
}

func newMockSubscriber() *mockSubscriber {
	return &mockSubscriber{
		messages:  make(chan *message.Message, 100),
		closeChan: make(chan struct{}),
	}
}

func (m *mockSubscriber) Subscribe(ctx context.Context, topic string) (<-chan *message.Message, error) {
	return m.messages, nil
}

func (m *mockSubscriber) Close() error {
	close(m.closeChan)
	return nil
}

func (m *mockSubscriber) sendMessage(msg *message.Message) {
	select {
	case m.messages <- msg:
	case <-time.After(100 * time.Millisecond):
	}
}

func TestWorkerInterfaceContract(t *testing.T) {
	worker := &mockWorker{name: "test", handleFunc: nil}

	assert.Equal(t, "test", worker.Name())
	assert.Equal(t, int32(0), worker.handleCount)

	msg := message.NewMessage("test-uuid", []byte(`{"test": "data"}`))
	err := worker.Handle(msg)

	assert.NoError(t, err)
	assert.Equal(t, int32(1), worker.handleCount)
}

func TestWorkerName(t *testing.T) {
	tests := []struct {
		name     string
		expected string
	}{
		{"attendance", "attendance"},
		{"payroll", "payroll"},
		{"notification", "notification"},
		{"location", "location"},
		{"", ""},
	}

	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			w := &mockWorker{name: tt.name}
			assert.Equal(t, tt.expected, w.Name())
		})
	}
}

func TestWorkerHandleError(t *testing.T) {
	worker := &mockWorker{
		name: "error-worker",
		handleFunc: func(msg *message.Message) error {
			return assert.AnError
		},
	}

	msg := message.NewMessage("test-uuid", []byte(`{}`))
	err := worker.Handle(msg)

	assert.Error(t, err)
	assert.Equal(t, assert.AnError, err)
}

func TestWorkerHandleConcurrent(t *testing.T) {
	worker := &mockWorker{name: "concurrent-worker"}
	numMessages := 100

	var wg sync.WaitGroup
	for i := 0; i < numMessages; i++ {
		wg.Add(1)
		go func() {
			defer wg.Done()
			msg := message.NewMessage("test-uuid", []byte(`{}`))
			worker.Handle(msg)
		}()
	}

	wg.Wait()
	assert.Equal(t, int32(numMessages), worker.handleCount)
}

func TestWorkerHandlePayloadParsing(t *testing.T) {
	tests := []struct {
		name     string
		payload  string
		expected string
	}{
		{"valid json", `{"employee_id": "emp-001", "event_type": "punch_in"}`, "emp-001"},
		{"empty object", `{}`, ""},
		{"null", `null`, ""},
		{"invalid json", `invalid`, ""},
	}

	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			receivedPayload := ""
			worker := &mockWorker{
				name: "parser-worker",
				handleFunc: func(msg *message.Message) error {
					var payload map[string]interface{}
					if err := json.Unmarshal(msg.Payload, &payload); err == nil {
						if empID, ok := payload["employee_id"].(string); ok {
							receivedPayload = empID
						}
					}
					return nil
				},
			}

			msg := message.NewMessage("test-uuid", []byte(tt.payload))
			worker.Handle(msg)

			assert.Equal(t, tt.expected, receivedPayload)
		})
	}
}

func TestWorkerHandleEmptyPayload(t *testing.T) {
	worker := &mockWorker{name: "empty-worker"}

	msg := message.NewMessage("test-uuid", []byte{})
	err := worker.Handle(msg)

	assert.NoError(t, err)
	assert.Equal(t, int32(1), worker.handleCount)
}

func TestWorkerHandleLargePayload(t *testing.T) {
	worker := &mockWorker{name: "large-worker"}

	largePayload := make([]byte, 1024*1024)
	for i := range largePayload {
		largePayload[i] = 'x'
	}

	msg := message.NewMessage("test-uuid", largePayload)
	err := worker.Handle(msg)

	assert.NoError(t, err)
	assert.Equal(t, int32(1), worker.handleCount)
}

func TestGetTopicForWorker(t *testing.T) {
	tests := []struct {
		workerName string
		expected   string
	}{
		{"attendance", "employeepro.attendance"},
		{"payroll", "employeepro.payroll"},
		{"", "employeepro."},
		{"worker123", "employeepro.worker123"},
		{"WORKER", "employeepro.WORKER"},
	}

	for _, tt := range tests {
		t.Run(tt.workerName, func(t *testing.T) {
			result := getTopicForWorker(tt.workerName)
			assert.Equal(t, tt.expected, result)
		})
	}
}

func TestNewWorkerRunner(t *testing.T) {
	logger := zaptest.NewLogger(t)
	cfg := config.AppConfig{}

	runner := NewWorkerRunner(cfg, logger)

	assert.NotNil(t, runner)
	assert.Equal(t, cfg, runner.cfg)
	assert.Equal(t, logger, runner.logger)
}

func TestRunWorkerWithNoWorkers(t *testing.T) {
	logger := zaptest.NewLogger(t)
	cfg := config.AppConfig{
		MQ: config.MQConfig{
			RedisHost:     "localhost:6379",
			ConsumerGroup: "test-group",
		},
	}

	ctx, cancel := context.WithTimeout(context.Background(), 100*time.Millisecond)
	defer cancel()

	err := RunWorker(ctx, cfg, logger)
	assert.NoError(t, err, "Running with no workers should not error, just start empty router")
}

func TestPublisherMock(t *testing.T) {
	pub := &mockPublisher{}

	err := pub.Publish("test-topic", message.NewMessage("uuid1", []byte("data1")))
	assert.NoError(t, err)

	err = pub.Publish("test-topic",
		message.NewMessage("uuid2", []byte("data2")),
		message.NewMessage("uuid3", []byte("data3")),
	)
	assert.NoError(t, err)

	assert.Len(t, pub.publishedMessages, 3)

	err = pub.Close()
	assert.NoError(t, err)
}

func TestSubscriberMock(t *testing.T) {
	sub := newMockSubscriber()
	ctx := context.Background()

	_, err := sub.Subscribe(ctx, "test-topic")
	assert.NoError(t, err)

	msg := message.NewMessage("test-uuid", []byte("test-data"))
	sub.sendMessage(msg)

	select {
	case received := <-sub.messages:
		assert.Equal(t, "test-uuid", received.UUID)
	case <-time.After(500 * time.Millisecond):
		t.Fatal("timeout waiting for message")
	}

	err = sub.Close()
	assert.NoError(t, err)
}
