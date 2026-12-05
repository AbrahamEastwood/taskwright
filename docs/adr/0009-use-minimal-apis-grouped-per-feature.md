# ADR 0009: Use Minimal APIs grouped per feature

- Status: Accepted
- Date: 2026-12-05

## Context

The API follows the feature slice structure of the application layer.

## Decision

- ASP.NET Core Minimal APIs, with one endpoint file per slice (for example `Api/Planning/Tasks/CreateTaskEndpoint.cs`).
- The API publishes an OpenAPI document (US-014) and the frontend gets a generated client from it (US-015).
- Errors are returned as RFC 7807 problem details (US-017).

## Consequences

- Endpoints sit next to the feature they belong to, with little ceremony.
- The OpenAPI contract has to stay accurate because the client is generated from it.
