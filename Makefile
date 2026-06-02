.PHONY: help docker-up docker-down docker-logs build run clean test

help:
	@echo "AI Engineering Knowledge Copilot - Makefile Commands"
	@echo "====================================================="
	@echo "docker-up        : Start all infrastructure services"
	@echo "docker-down      : Stop all infrastructure services"
	@echo "docker-logs      : View Docker container logs"
	@echo "docker-clean     : Remove volumes and clean up"
	@echo "build            : Build all services"
	@echo "build-auth       : Build Auth Service"
	@echo "build-gateway    : Build API Gateway"
	@echo "build-ingestion  : Build Ingestion Service"
	@echo "build-embedding  : Build Embedding Service"
	@echo "build-query      : Build Query Service"
	@echo "run-auth         : Run Auth Service"
	@echo "run-gateway      : Run API Gateway"
	@echo "run-ingestion    : Run Ingestion Service"
	@echo "run-embedding    : Run Embedding Service"
	@echo "run-query        : Run Query Service"
	@echo "clean            : Clean build artifacts"
	@echo "test             : Run all tests"
	@echo "logs-auth        : View Auth Service logs"
	@echo "logs-gateway     : View API Gateway logs"
	@echo "logs-ingestion   : View Ingestion Service logs"
	@echo "logs-embedding   : View Embedding Service logs"
	@echo "logs-query       : View Query Service logs"

# Docker commands
docker-up:
	docker-compose up -d
	@echo "Infrastructure started. Kafka UI: http://localhost:8090"

docker-down:
	docker-compose down

docker-logs:
	docker-compose logs -f

docker-ps:
	docker-compose ps

docker-clean:
	docker-compose down -v
	@echo "All containers and volumes removed"

# Build commands
build:
	mvn clean install -DskipTests

build-auth:
	cd auth-service && mvn clean package -DskipTests

build-gateway:
	cd api-gateway && mvn clean package -DskipTests

build-ingestion:
	cd ingestion-service && mvn clean package -DskipTests

build-embedding:
	cd embedding-service && mvn clean package -DskipTests

build-query:
	cd query-service && mvn clean package -DskipTests

# Clean commands
clean:
	mvn clean
	find . -type d -name target -exec rm -rf {} + 2>/dev/null || true

# Test commands
test:
	mvn test

# Run commands (individual services)
run-auth:
	cd auth-service && mvn spring-boot:run

run-gateway:
	cd api-gateway && mvn spring-boot:run

run-ingestion:
	cd ingestion-service && mvn spring-boot:run

run-embedding:
	cd embedding-service && mvn spring-boot:run

run-query:
	cd query-service && mvn spring-boot:run

# Database commands
db-connect:
	psql postgresql://postgres:postgres123@localhost:5432/ai_copilot

db-reset:
	@echo "Resetting database..."
	docker-compose down
	docker volume rm ai-engineering-knowledge-copilot_postgres_data
	docker-compose up -d postgres
	@echo "Database reset complete. Waiting for initialization..."
	sleep 10
	docker-compose logs postgres

# Kafka commands
kafka-topics:
	docker exec ai-copilot-kafka kafka-topics --bootstrap-server kafka:29092 --list

kafka-describe-topic:
	@read -p "Enter topic name: " topic; \
	docker exec ai-copilot-kafka kafka-topics --bootstrap-server kafka:29092 --describe --topic $$topic

# Qdrant health check
qdrant-health:
	curl -s http://localhost:6333/health | jq .

# Maven dependency tree
deps:
	mvn dependency:tree

# Format code (requires plugin)
format:
	mvn spotless:apply

# IDE setup
idea-gen:
	mvn idea:idea

# Quick test setup
quick-start: docker-up build
	@echo "Quick start complete!"
	@echo "Next steps:"
	@echo "1. Terminal 1: make run-auth"
	@echo "2. Terminal 2: make run-gateway"
	@echo "3. Terminal 3: make run-ingestion"
	@echo "4. Terminal 4: make run-embedding"
	@echo "5. Terminal 5: make run-query"
