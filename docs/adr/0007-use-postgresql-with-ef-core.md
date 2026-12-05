# ADR 0007: Use PostgreSQL with EF Core

- Status: Accepted
- Date: 2026-12-05

## Context

The backend needs a relational database that is free to host and easy for contributors to run.

## Decision

- PostgreSQL is the database, accessed through EF Core (Npgsql).
- Optimistic concurrency uses the PostgreSQL `xmin` column on aggregates (US-032).
- Migrations live in Infrastructure and are applied by a separate migration runner, not on API startup in production (US-104).
- Integration tests run against real PostgreSQL with Testcontainers.
- Search starts with PostgreSQL full-text search (US-063).

## Consequences

- A larger contributor pool and cheap hosting, including the Neon free tier used for the demo.
- Only one database provider has to be tested (SQL Server support was dropped as an improvement, I9).

## Alternatives considered

- SQL Server and Marten.
