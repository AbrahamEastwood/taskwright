# ADR 0004: Use DDD, Clean Architecture and feature slices

- Status: Accepted
- Date: 2026-12-05

## Context

The maintainer wants a codebase that shows good architecture and stays maintainable as it grows.

## Decision

- **Clean Architecture** with the dependency rule: Domain ← Application ← Infrastructure/Api. Inner layers never reference outer layers.
- **Feature slices:** code is grouped by feature (CreateTask, MoveTask, ...), not by technical type. Each slice owns its command or query, handler, validator, endpoint and tests.
- **DDD:** aggregates protect invariants, value objects replace primitives, domain events describe what happened.
- **Same shape front and back:** feature folders on both sides, named the same.
- Handlers return a `Result<T>` and do not throw for expected failures. Queries may bypass the aggregates and project straight from EF (`AsNoTracking` + `Select`).
- Architecture tests (NetArchTest or ArchUnitNET) enforce the dependency rule (US-012).

## Consequences

- Layering is enforced by tests, so it survives contributor turnover.
- There is more structure than a simple CRUD app needs. That is accepted on purpose.
