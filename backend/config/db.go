package config

type DBConfig struct {
	Dialect        string `envconfig:"DB_DIALECT" default:"postgres"`
	Host           string `envconfig:"DB_HOST" default:"localhost"`
	Port           int    `envconfig:"DB_PORT" default:"5432"`
	Username       string `envconfig:"DB_USERNAME"`
	Password       string `envconfig:"DB_PASSWORD"`
	Db             string `envconfig:"DB_NAME"`
	QueryString    string `envconfig:"DB_QUERYSTRING" default:"sslmode=disable"`
	SQLiteFilePath string `envconfig:"SQLITE_FILEPATH"`
}
