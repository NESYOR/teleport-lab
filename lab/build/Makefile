image_tag_teleport=teleport:18.7.1

.PHONY: help build up down logs clean status init

help:
	@echo "Teleport POC Lab Commands:"
	@echo "  make build        - Build Docker images"
	@echo "  make up           - Start all containers"
	@echo "  make down         - Stop all containers"
	@echo "  make logs         - Follow logs from all services"
	@echo "  make status       - Show status of all services"
	@echo "  make clean        - Remove containers and volumes"
	@echo "  make init         - Initialize the lab"
	@echo "  make shell-auth1  - Connect to auth1 container"
	@echo "  make shell-proxy1 - Connect to proxy1 container"
	@echo "  make shell-node1  - Connect to node1 container"

build:
	cd ../.. && docker-compose build

up:
	cd ../.. && docker-compose up -d
	@echo "Teleport POC Lab started!"
	@echo "🔐 Auth1: localhost:3025"
	@echo "🔐 Auth2: localhost:3026"
	@echo "🌐 Proxy1 Web UI: http://localhost:3080"
	@echo "🌐 Proxy2 Web UI: http://localhost:3180"
	@echo "📊 SSH Proxy1: localhost:3023"
	@echo "📊 SSH Proxy2: localhost:3123"
	@echo ""
	@echo "Waiting for services to be healthy..."
	@sleep 10
	@make status

down:
	cd ../.. && docker-compose down

logs:
	cd ../.. && docker-compose logs -f

logs-auth1:
	cd ../.. && docker-compose logs -f auth1

logs-auth2:
	cd ../.. && docker-compose logs -f auth2

logs-proxy1:
	cd ../.. && docker-compose logs -f proxy1

logs-proxy2:
	cd ../.. && docker-compose logs -f proxy2

logs-nodes:
	cd ../.. && docker-compose logs -f node1 node2 node3 node4

status:
	cd ../.. && docker-compose ps

clean:
	cd ../.. && docker-compose down -v
	@echo "Cleaned up all containers and volumes"

shell-auth1:
	cd ../.. && docker-compose exec auth1 /bin/bash

shell-auth2:
	cd ../.. && docker-compose exec auth2 /bin/bash

shell-proxy1:
	cd ../.. && docker-compose exec proxy1 /bin/bash

shell-proxy2:
	cd ../.. && docker-compose exec proxy2 /bin/bash

shell-node1:
	cd ../.. && docker-compose exec node1 /bin/bash

shell-node2:
	cd ../.. && docker-compose exec node2 /bin/bash

shell-node3:
	cd ../.. && docker-compose exec node3 /bin/bash

shell-node4:
	cd ../.. && docker-compose exec node4 /bin/bash

restart-auth:
	cd ../.. && docker-compose restart auth1 auth2

restart-proxy:
	cd ../.. && docker-compose restart proxy1 proxy2

restart-nodes:
	cd ../.. && docker-compose restart node1 node2 node3 node4

# Test connectivity
test-connectivity:
	@echo "Testing Teleport cluster connectivity..."
	cd ../.. && docker-compose exec proxy1 tctl status

# Initialize admin user (run after cluster is up)
init-admin:
	cd ../.. && docker-compose exec auth1 tctl users add teleport --roles=admin

# List all nodes
list-nodes:
	cd ../.. && docker-compose exec proxy1 tctl nodes list

# Show auth server info
info:
	cd ../.. && docker-compose exec auth1 teleport status

build-dev-teleport-image:
	docker build -t ${image_tag_teleport} --build-arg TELEPORT_VERSION=18.7.1 -f Dockerfile-teleport .