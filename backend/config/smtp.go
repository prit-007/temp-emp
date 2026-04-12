package config

type SMTPConfig struct {
	Host       string `envconfig:"SMTP_HOST" default:""`
	Port       int    `envconfig:"SMTP_PORT" default:587`
	Username   string `envconfig:"SMTP_USERNAME" default:""`
	Password   string `envconfig:"SMTP_PASSWORD" default:""`
	FromEmail  string `envconfig:"SMTP_FROM_EMAIL" default:""`
	FromName   string `envconfig:"SMTP_FROM_NAME" default:"EmployeePro"`
	UseTLS     bool   `envconfig:"SMTP_USE_TLS" default:true`
	MaxRetries int    `envconfig:"SMTP_MAX_RETRIES" default:3`
}
