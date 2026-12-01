package workers

import (
	"context"

	"github.com/ThreeDotsLabs/watermill"
	"github.com/ThreeDotsLabs/watermill/message"
	"go.uber.org/zap"

	"github.com/employeepro/backend/config"
	wm "github.com/employeepro/backend/pkg/watermill"
)

type Worker interface {
	Handle(msg *message.Message) error
	Name() string
}

type workerRunner struct {
	cfg    config.AppConfig
	logger *zap.Logger
}

func NewWorkerRunner(cfg config.AppConfig, logger *zap.Logger) *workerRunner {
	return &workerRunner{
		cfg:    cfg,
		logger: logger,
	}
}

func (r *workerRunner) Run(ctx context.Context, workers ...Worker) error {
	sub, err := wm.InitSubscriber(r.cfg)
	if err != nil {
		return err
	}

	pub, err := wm.InitPublisher(r.cfg, false)
	if err != nil {
		return err
	}

	r.logger.Info("watermill subscriber and publisher initialized", zap.String("consumer_group", r.cfg.MQ.ConsumerGroup))

	router, err := message.NewRouter(message.RouterConfig{}, watermill.NewStdLogger(false, false))
	if err != nil {
		return err
	}

	for _, w := range workers {
		workerName := w.Name()
		topic := getTopicForWorker(workerName)
		logger := r.logger
		worker := w

		router.AddHandler(
			workerName,
			topic,
			sub,
			topic,
			pub,
			func(msg *message.Message) ([]*message.Message, error) {
				logger.Info("processing message", zap.String("worker", workerName), zap.String("message_id", msg.UUID))
				err := worker.Handle(msg)
				if err != nil {
					logger.Error("worker failed to handle message", zap.Error(err), zap.String("worker", workerName))
					return nil, err
				}
				logger.Info("message processed successfully", zap.String("worker", workerName))
				return nil, nil
			},
		)
	}

	r.logger.Info("starting worker router", zap.Int("workers", len(workers)))

	errChan := make(chan error, 1)
	go func() {
		errChan <- router.Run(ctx)
	}()

	select {
	case err := <-errChan:
		return err
	case <-ctx.Done():
		r.logger.Info("shutting down worker router")
		_ = pub.Close()
		return router.Close()
	}
}

func getTopicForWorker(workerName string) string {
	return "employeepro." + workerName
}

func RunWorker(ctx context.Context, cfg config.AppConfig, logger *zap.Logger, workers ...Worker) error {
	runner := NewWorkerRunner(cfg, logger)
	return runner.Run(ctx, workers...)
}
