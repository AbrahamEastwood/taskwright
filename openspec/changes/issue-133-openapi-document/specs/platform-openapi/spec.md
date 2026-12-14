# Spec Delta

## Purpose

Defines the machine-readable OpenAPI contract published by the Taskwright backend in development and emitted at build time for CI artifact collection and frontend client generation.

## ADDED Requirements

### Requirement: Development OpenAPI endpoint

The system SHALL serve the machine-readable OpenAPI JSON document at `GET /openapi/v1.json` when running in the `Development` environment and SHALL NOT expose it in non-development environments.

#### Scenario: Development environment serves OpenAPI JSON

- **WHEN** a client sends `GET /openapi/v1.json` to the API running in the `Development` environment
- **THEN** the response status is 200 with a JSON content type and a valid OpenAPI document containing `openapi`, `info`, and `paths`

#### Scenario: Non-development environments hide the OpenAPI endpoint

- **WHEN** a client sends `GET /openapi/v1.json` to the API running in `Production`
- **THEN** the response status is 404

### Requirement: Development OpenAPI endpoint bypasses authentication

The system SHALL serve `GET /openapi/v1.json` in `Development` without requiring credentials, even once authentication protects API feature endpoints.

#### Scenario: Unauthenticated caller in development

- **WHEN** an unauthenticated client sends `GET /openapi/v1.json` while the API runs in `Development`
- **THEN** the response status is 200 and never 401 or 403

### Requirement: Documented API operations carry complete contract metadata

Every HTTP operation included in the published OpenAPI document SHALL define a unique non-empty operation name (`operationId`), at least one feature tag, and typed schemas for its responses and any request body.

#### Scenario: Published operations have operation names, feature tags, and typed schemas

- **WHEN** a consumer inspects all operations in the published OpenAPI document
- **THEN** every operation has a unique non-empty `operationId`, at least one tag matching its feature, explicit response schemas, and a typed request body schema when accepting a payload

#### Scenario: Infrastructure probes and root placeholder are excluded from the contract

- **WHEN** a consumer inspects `paths` in the published OpenAPI document
- **THEN** `/health`, `/alive`, and the temporary root placeholder `/` are not included in the API client contract

### Requirement: Build-time OpenAPI document emission

Building the API project SHALL emit the OpenAPI JSON document to `artifacts/openapi/openapi.json` without requiring a running database or live HTTP server.

#### Scenario: API build produces the OpenAPI artifact

- **WHEN** the API project is built in a clean workspace
- **THEN** `artifacts/openapi/openapi.json` is written as valid OpenAPI JSON matching the document served at `GET /openapi/v1.json`
