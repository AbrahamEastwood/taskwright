# platform-health Specification

## Purpose

Describes the process-level liveness and dependency-aware readiness probes that orchestrators (Docker Compose, Cloud Run, Aspire) use to start, route and restart the Taskwright backend.

## Requirements

### Requirement: Liveness probe

The system SHALL expose `GET /alive` that returns HTTP 200 whenever the API process is running, without consulting any external dependency.

#### Scenario: Process is running

- **WHEN** a client sends `GET /alive` to a running API process
- **THEN** the response status is 200

### Requirement: Readiness probe

The system SHALL expose `GET /health` that returns HTTP 200 only when the API process can reach its PostgreSQL database, and a 5xx status when it cannot.

#### Scenario: API and database reachable

- **WHEN** a client sends `GET /health` while the database accepts connections with the configured connection string
- **THEN** the response status is 200

#### Scenario: Database unreachable

- **WHEN** a client sends `GET /health` while the database cannot be reached
- **THEN** the response status is 503

### Requirement: Health endpoints bypass authentication

The system SHALL serve `GET /health` and `GET /alive` without requiring credentials, both before authentication exists and once the API authenticates other routes.

#### Scenario: Unauthenticated caller

- **WHEN** a client sends `GET /health` or `GET /alive` without any credentials while other routes require authentication
- **THEN** the response status is determined by the probe outcome alone and is never 401 or 403

### Requirement: Health endpoints are safe to poll

The system SHALL keep both probe endpoints side-effect free and fast to answer, so orchestrators can poll them frequently.

#### Scenario: Repeated polling

- **WHEN** a client sends `GET /alive` or `GET /health` repeatedly
- **THEN** each response leaves application and database state unchanged
