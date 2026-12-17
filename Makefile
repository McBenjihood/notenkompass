.PHONY: install db-up db-down backend frontend test test-backend test-frontend lint eslint checkstyle pmd spotbugs build docker docker-clean sonar-up sonar-down clean frontend-ci-install frontend-build sonar-analysis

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
	cd backend && ./mvnw -B clean test

test-frontend:
	cd frontend && npm test -- --watch=false

lint:
	cd frontend && npm run lint

eslint: lint

checkstyle:
	cd backend && ./mvnw -B checkstyle:check

pmd:
	cd backend && ./mvnw -B pmd:check

spotbugs:
	cd backend && ./mvnw -B spotbugs:check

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

frontend-ci-install:
	cd frontend && npm ci

frontend-build:
	cd frontend && npm run build

sonar-analysis:
	cd backend && ./mvnw -B verify org.sonarsource.scanner.maven:sonar-maven-plugin:sonar \
		-Dsonar.projectKey=Notenkompass \
		-Dsonar.host.url="$$SONAR_HOST_URL" \
		-Dsonar.token="$$SONAR_TOKEN"
