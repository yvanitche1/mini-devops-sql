include .env
export
.PHONY: up down migrate test report all

up:
	docker compose up -d postgres
	@echo "Waiting for postgres to be healthy..."
	@until docker compose exec -T postgres pg_isready -U $$POSTGRES_USER -d $$POSTGRES_DB > /dev/null 2>&1; do sleep 1; done
	@echo "Postgres is ready."

migrate: up
	docker compose run --rm flyway migrate
	@echo "Migrations applied."

test:
	@echo "Running SQL query tests..."
	@docker compose exec -T postgres psql -U $(POSTGRES_USER) -d $(POSTGRES_DB) -v ON_ERROR_STOP=1 < tests/test_queries.sql | tee reports/test_output.txt
	@if grep -q "ALL TESTS PASSED" reports/test_output.txt; then \
		echo "✅ Tests passed"; \
	else \
		echo "❌ Tests failed"; \
		exit 1; \
	fi


report: test
	@echo "=== Test Report ===" > reports/report.txt
	@date >> reports/report.txt
	@cat reports/test_output.txt >> reports/report.txt
	@echo "Report generated at reports/report.txt"

all: migrate test report

down:
	docker compose down -v