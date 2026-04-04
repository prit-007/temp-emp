package events

import (
	"github.com/asaskevich/EventBus"
	"go.uber.org/zap"
)

type Events struct {
	bus    EventBus.Bus
	logger *zap.Logger
}

func NewEventBus(logger *zap.Logger) *Events {
	return &Events{
		bus:    EventBus.New(),
		logger: logger,
	}
}

func (e *Events) SubscribeAll() error {
	// Register event subscribers here
	return nil
}

func (e *Events) Publish(topic string, args ...interface{}) {
	e.bus.Publish(topic, args...)
	e.logger.Debug("event published", zap.String("topic", topic))
}

func (e *Events) Subscribe(topic string, fn interface{}) error {
	return e.bus.Subscribe(topic, fn)
}
