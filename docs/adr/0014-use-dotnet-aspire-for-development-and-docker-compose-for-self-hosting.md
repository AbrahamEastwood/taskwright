# ADR 0014: Use .NET Aspire for development and Docker Compose for self-hosting

- Status: Accepted
- Date: 2026-12-05

## Context

Contributors need a one-command development setup, and self-hosters need a path that needs no development tooling.

## Decision

- **Development:** `Taskwright.AppHost` starts PostgreSQL, the migration runner, the API and the Angular dev server, with the Aspire dashboard for logs and health (US-006, US-101, US-103). `Taskwright.ServiceDefaults` provides health checks, logging and resilience (US-102). This is improvement I3.
- **Self-hosting:** `docker compose up` starts PostgreSQL, the migration job, the API and the web container without Aspire or the .NET SDK (US-007). Settings come from `.env`, with `.env.example` as the reference (US-105).
- Multi-architecture images are published to GHCR on release (US-112, improvement I6).

## Consequences

- A fast start for contributors and a simple path for self-hosters.
- Contributors have one more tool to learn.
