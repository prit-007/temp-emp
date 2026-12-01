package watermill

import (
	"github.com/ThreeDotsLabs/watermill"
	"github.com/ThreeDotsLabs/watermill-redisstream/pkg/redisstream"
	"github.com/ThreeDotsLabs/watermill/message"
	"github.com/redis/go-redis/v9"

	"github.com/employeepro/backend/config"
)

type WatermillPublisher struct {
	publisher *redisstream.Publisher
}

func InitPublisher(cfg config.AppConfig, track bool) (*WatermillPublisher, error) {
	client := redis.NewClient(&redis.Options{
		Addr: cfg.MQ.RedisHost,
	})

	pub, err := redisstream.NewPublisher(redisstream.PublisherConfig{
		Client: client,
	}, watermill.NewStdLogger(false, false))
	if err != nil {
		return nil, err
	}

	return &WatermillPublisher{publisher: pub}, nil
}

func (w *WatermillPublisher) Publish(topic string, msgs ...*message.Message) error {
	for _, msg := range msgs {
		if err := w.publisher.Publish(topic, msg); err != nil {
			return err
		}
	}
	return nil
}

func (w *WatermillPublisher) Close() error {
	if w.publisher != nil {
		return w.publisher.Close()
	}
	return nil
}
