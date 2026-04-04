.DEFAULT_GOAL := intro

intro:
	@echo "please specify a target {start-api, start-api-dev, test, migrate-up, migrate-down, build, swagger-gen}"

start-api:
	go run app.go api

start-api-dev:
	@nodemon --exec go run app.go api --signal SIGTERM

test:
	go test -v ./...

clean-test-cache:
	go clean -testcache && go test ./...

test-wo-cache: clean-test-cache test

test-race:
	go test -race -v ./...

migrate-up:
	go run app.go migrate up

migrate-down:
	go run app.go migrate down

build:
	go build -o=employeepro .

install:
	go build -ldflags="-s -w" -o=employeepro .

docker-up:
	docker-compose up -d

docker-down:
	docker-compose down

docker-logs:
	docker-compose logs -f