package main

import (
	"go.uber.org/zap"

	"github.com/employeepro/backend/cli"
	"github.com/employeepro/backend/config"
	"github.com/employeepro/backend/logger"
)

func main() {
	cfg := config.GetConfig()

	log, err := logger.NewRootLogger(cfg.Debug, cfg.IsDevelopment)
	if err != nil {
		panic(err)
	}
	zap.ReplaceGlobals(log)

	err = cli.Init(cfg, log)
	if err != nil {
		panic(err)
	}
}
