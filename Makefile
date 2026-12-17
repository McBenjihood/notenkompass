.PHONY: install db-up db-down backend frontend test test-backend test-frontend lint build docker docker-clean sonar-up sonar-down clean

install:
	cd backend && ./mvnw -B dependency:go-offline
	cd frontend && npm install

db-up:
	docker compose -f backend/compose.yaml up -d

db-down:
	docker compose -f backend/compose.yaml down

backend:
	cd backend && ./mvnw spring-boot:run

frontend:
	cd frontend && npm start

test: test-backend test-frontend

test-backend:
	cd backend && ./mvnw test

test-frontend:
	cd frontend && npm test -- --watch=false

lint:
	cd frontend && npm run lint

build:
	cd backend && ./mvnw clean package
	cd frontend && npm run build

docker:
	docker build -t grade-compass-backend:latest backend

docker-clean:
	docker rm -f grade-compass-backend 2>/dev/null || true
	docker compose -f backend/compose.yaml down
	docker rmi -f grade-compass-backend:latest 2>/dev/null || true

sonar-up:
	docker compose -f local/compose.yaml up -d

sonar-down:
	docker compose -f local/compose.yaml down

clean:
	cd backend && ./mvnw clean
