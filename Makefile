include .env
export
export PROJECT_ROOT:=$(shell pwd)


env-up:
	@docker compose up -d todoapp-postgres

env-down:
	@docker compose down todoapp-postgres

env-port-forward:
	@docker compose up -d port-forwarder

env-port-close:
	@docker compose down port-forwarder

env-cleanup:
	@read -p "Remove all volume files? All data will be lost. [y/n]: " ans; \
	if [ "$$ans" = "y" ]; then \
		docker compose down todoapp-postgres && \
		rm -rf out/pgdata && \
		echo "Cleanup completed"; \
	else \
		echo "Cleanup cancelled"; \
	fi

migrate-create:
	@if [ -z "$(seq)" ]; then \
		echo "❌ Usage: make migrate-create seq=name"; \
		exit 1; \
	fi; \
	mkdir -p migrations
	timestamp=$$(date +%Y%m%d%H%M%S); \
	up_file="migrations/$${timestamp}_$(seq).up.sql"; \
	down_file="migrations/$${timestamp}_$(seq).down.sql"; \
	echo "-- migrate:up" > "$$up_file"; \
	echo "-- migrate:down" > "$$down_file"; \
	echo "✅ Created: $$up_file"; \
	echo "✅ Created: $$down_file"

migrate-up:
	@make migrate-action action=up

migrate-down:
	@make migrate-action action=down

migrate-action:
	@if [ -z "$(action)" ]; then \
		echo "❌ Usage: make migrate-action action=up"; \
		exit 1; \
	fi; \
	docker compose run --rm todoapp-postgres-migrate \
		-path /migrations \
		-database "postgres://${POSTGRES_USER}:${POSTGRES_PASSWORD}@todoapp-postgres:5432/${POSTGRES_DB}?sslmode=disable" \
		"$(action)"