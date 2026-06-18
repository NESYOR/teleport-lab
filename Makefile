#!/bin/bash
# Makefile in root for convenience

.PHONY: help init up down logs status clean health setup-user list-nodes

help:
	@echo "Teleport POC Lab - Root Makefile"
	@echo ""
	@echo "Quick Commands:"
	@echo "  make init          - Initialize and start the cluster"
	@echo "  make up            - Start the cluster"
	@echo "  make down          - Stop the cluster"
	@echo "  make logs          - View real-time logs"
	@echo "  make status        - Check cluster status"
	@echo "  make health        - Health check all services"
	@echo "  make clean         - Remove all containers and volumes"
	@echo ""
	@echo "Advanced:"
	@echo "  make build         - Build Docker images"
	@echo "  make setup-user    - Create test user (usage: make setup-user USER=alice ROLE=admin)"
	@echo "  make list-nodes    - List all nodes in cluster"
	@echo ""
	@echo "Inside ./lab/build:"
	@echo "  cd lab/build && make help"

init:
	@bash ./init-cluster.sh

up:
	docker compose up -d
	@echo "Cluster started!"
	@make status

down:
	docker compose down

logs:
	docker compose logs -f

status:
	docker compose ps

build:
	docker compose build

clean:
	docker compose down -v
	@echo "Cleaned!"

health:
	@bash ./health-check.sh

setup-user:
	@bash ./setup-user.sh $(USER) $(ROLE)

list-nodes:
	@bash ./list-nodes.sh

restart-all:
	docker compose restart

restart-auth:
	docker compose restart auth1 auth2

restart-proxy:
	docker compose restart proxy1 proxy2

restart-nodes:
	docker compose restart node1 node2 node3 node4
