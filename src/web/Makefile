.PHONY: dev build start lint typecheck test test-e2e docker-up docker-down docker-dev

# Local Development Commands
dev:
	npm run dev

build:
	npm run build

start:
	npm run start

lint:
	npm run lint

typecheck:
	npm run typecheck

test:
	npm run test

test-e2e:
	npm run test:e2e

# Docker Commands
docker-network:
	docker network inspect healthdastaan-net >/dev/null 2>&1 || docker network create healthdastaan-net

docker-up: docker-network
	docker compose up --build -d

docker-down:
	docker compose down

docker-dev: docker-network
	docker compose -f docker-compose.yml -f docker-compose.dev.yml up --build
