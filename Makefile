# filkom-canteen: api/ (Go + Gin) + auth/ (PHP)
# api  -> http://localhost:$(API_PORT)
# auth -> http://localhost:$(AUTH_PORT)
# Both read the same postgres database; auth issues the JWTs the api checks.

# Override any of these when a port is taken: make setup dev DB_PORT=55432
DB_PORT    ?= 5432
REDIS_PORT ?= 6379
API_PORT   ?= 5700
AUTH_PORT  ?= 5701
export DB_PORT REDIS_PORT

API_ENV  := api/.env
AUTH_ENV := auth/.env
DEV_JWT_SECRET ?= dev-jwt-secret

.PHONY: help setup dev dev-api dev-auth db-up db-down migrate test

help:
	@echo "make setup     - install deps, write $(API_ENV) and $(AUTH_ENV)"
	@echo "make dev       - start postgres + redis, then api and auth (Ctrl-C stops all)"
	@echo "make dev-api   - run only the api with air live reload"
	@echo "make dev-auth  - run only the auth service (php -S)"
	@echo "make db-up     - start dev postgres and redis"
	@echo "make db-down   - stop dev postgres and redis"
	@echo "make migrate   - apply api migrations (needs make db-up)"
	@echo "make test      - run api tests"
	@echo ""
	@echo "Ports: DB_PORT=$(DB_PORT) REDIS_PORT=$(REDIS_PORT) API_PORT=$(API_PORT) AUTH_PORT=$(AUTH_PORT). Rerun setup after changing them."

# Writes local config only when the file does not exist yet.
setup:
	@[ -f $(API_ENV) ] || printf '%s\n' \
		APP_ENV=development APP_PORT=$(API_PORT) APP_URL=http://localhost:$(API_PORT) \
		DB_HOST=localhost DB_PORT=$(DB_PORT) DB_USER=postgres DB_PASS=postgres DB_NAME=filkom_canteen \
		JWT_SECRET_KEY=$(DEV_JWT_SECRET) JWT_EXP_TIME=86400 JWT_USER_ROLE=User JWT_ADMIN_ROLE=Admin \
		REDIS_HOST=localhost REDIS_PORT=$(REDIS_PORT) REDIS_PASS= API_KEY=dev-api-key > $(API_ENV)
	@[ -f $(AUTH_ENV) ] || printf '%s\n' \
		APP_PORT=$(AUTH_PORT) \
		DB_HOST=localhost DB_PORT=$(DB_PORT) DB_NAME=filkom_canteen DB_USER=postgres DB_PASS=postgres \
		JWT_SECRET_KEY=$(DEV_JWT_SECRET) JWT_EXP_TIME=86400 > $(AUTH_ENV)
	cd api && go mod download
	cd auth && composer install --no-interaction --quiet

db-up:
	docker compose -f compose.dev.yml up -d --wait

db-down:
	docker compose -f compose.dev.yml down

dev: db-up
	@trap 'trap - INT TERM; kill 0' INT TERM; \
	$(MAKE) dev-api & \
	$(MAKE) dev-auth & \
	wait

dev-api:
	$(MAKE) -C api air

dev-auth:
	$(MAKE) -C auth run

migrate:
	$(MAKE) -C api migrate-up

test:
	$(MAKE) -C api test
