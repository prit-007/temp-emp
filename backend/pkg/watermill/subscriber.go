package watermill

import (
	"github.com/ThreeDotsLabs/watermill"
	"github.com/ThreeDotsLabs/watermill-redisstream/pkg/redisstream"
	"github.com/redis/go-redis/v9"

	"github.com/employeepro/backend/config"
)

func InitSubscriber(cfg config.AppConfig) (*redisstream.Subscriber, error) {
	client := redis.NewClient(&redis.Options{
		Addr: cfg.MQ.RedisHost,
	})

	sub, err := redisstream.NewSubscriber(redisstream.SubscriberConfig{
		Client:        client,
		ConsumerGroup: cfg.MQ.ConsumerGroup,
	}, watermill.NewStdLogger(false, false))
	if err != nil {
		return nil, err
	}
	return sub, nil
}
