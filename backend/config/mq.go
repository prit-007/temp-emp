package config

type MQConfig struct {
	Dialect       string `envconfig:"MQ_DIALECT" default:"redis"`
	Track         bool   `envconfig:"MQ_TRACK"`
	Debug         bool   `envconfig:"MQ_DEBUG"`
	DeadLetterQ   string `envconfig:"DEAD_LETTER_QUEUE"`
	HandlerName   string `envconfig:"HANDLER_NAME"`
	RedisHost     string `envconfig:"REDIS_HOST"`
	RedisUsername  string `envconfig:"REDIS_USERNAME"`
	RedisPassword  string `envconfig:"REDIS_PASSWORD"`
	ConsumerGroup string `envconfig:"CONSUMER_GROUP"`
}
