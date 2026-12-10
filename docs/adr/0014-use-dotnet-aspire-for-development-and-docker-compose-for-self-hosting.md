# ADR 0014: Use .NET Aspire for development and Docker Compose for self-hosting

- Status: Accepted
- Date: 2026-12-05

## Context

Contributors need a one-command development setup, and self-hosters need a path that needs no development tooling.

## Decision

- **Development:** `Taskwright.AppHost` starts PostgreSQL, the migration runner, the API and the Angular dev server, with the Aspire dashboard for logs and health (#125, #220, #222). `Taskwright.ServiceDefaults` provides health checks, logging and resilience (#221). This is improvement I3.
- **Self-hosting:** `docker compose up` starts PostgreSQL, the migration job, the API and the web container without Aspire or the .NET SDK (#126). Settings come from `.env`, with `.env.example` as the reference (#224).
- Multi-architecture images are published to GHCR on release (#231, improvement I6).

## Consequences

- A fast start for contributors and a simple path for self-hosters.
- Contributors have one more tool to learn.
