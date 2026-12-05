# ADR 0008: Use one DbContext with a schema per bounded context

- Status: Accepted
- Date: 2026-12-05

## Context

Each bounded context should have its own persistence boundary without the overhead of several contexts.

## Decision

- A single `DbContext` maps each bounded context to its own PostgreSQL schema (`planning.Tasks`, `identity.Users`).
- Mapping goes through `IEntityTypeConfiguration<T>` classes next to the aggregate's infrastructure code.
- Strongly typed IDs and value objects use value converters.
- A test fails when an entity is mapped to the default schema or to another context's schema (US-107).

## Consequences

- Schemas keep the contexts separate and ease a later split.
- Transactions across contexts remain possible, so the architecture tests must guard against misuse.

## Alternatives considered

- One DbContext per bounded context.
