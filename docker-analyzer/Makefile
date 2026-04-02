.PHONY: help build up down restart logs clean rebuild

# Default target
help:
	@echo "Hasura Query Analyzer - Docker Commands"
	@echo "========================================"
	@echo "make build    - Build the Docker image"
	@echo "make up       - Start the container"
	@echo "make down     - Stop the container"
	@echo "make restart  - Restart the container"
	@echo "make logs     - View container logs"
	@echo "make clean    - Remove containers and volumes"
	@echo "make rebuild  - Rebuild and restart"
	@echo "make ps       - Show container status"

# Build the image
build:
	docker-compose build

# Start the container
up:
	docker-compose up -d
	@echo ""
	@echo "Query Analyzer is running at http://localhost:3000"

# Stop the container
down:
	docker-compose down

# Restart the container
restart:
	docker-compose restart

# View logs
logs:
	docker-compose logs -f query-analyzer

# Clean up everything
clean:
	docker-compose down -v
	docker system prune -f

# Rebuild from scratch
rebuild:
	docker-compose down
	docker-compose build --no-cache
	docker-compose up -d
	@echo ""
	@echo "Query Analyzer rebuilt and running at http://localhost:3000"

# Show container status
ps:
	docker-compose ps

# Execute shell in container
shell:
	docker-compose exec query-analyzer sh

# Test health endpoint
health:
	@echo "Testing health endpoint..."
	@curl -s http://localhost:3000/health || echo "Container not responding"

