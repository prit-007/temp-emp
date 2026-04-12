package config

type SMTPConfig struct {
	Host       string `envconfig:"SMTP_HOST"`
	Port       int    `envconfig:"SMTP_PORT"`
	Username   string `envconfig:"SMTP_USERNAME"`
	Password   string `envconfig:"SMTP_PASSWORD"`
	FromEmail  string `envconfig:"SMTP_FROM_EMAIL"`
	FromName   string `envconfig:"SMTP_FROM_NAME"`
	UseTLS     bool   `envconfig:"SMTP_USE_TLS"`
	MaxRetries int    `envconfig:"SMTP_MAX_RETRIES"`
}
