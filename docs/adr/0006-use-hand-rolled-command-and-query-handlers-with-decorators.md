# ADR 0006: Use hand-rolled command and query handlers with decorators

- Status: Accepted
- Date: 2026-12-05

## Context

Commands and queries need a dispatcher and shared cross-cutting behavior.

## Decision

- A hand-rolled dispatcher with small handler interfaces.
- Decorators wrap every handler for validation, logging, transactions and authorization, in a defined and tested order (US-109).
- No MediatR and no Wolverine.

## Consequences

- No dependency on a third-party mediator library and no licensing surprises.
- The project has to maintain the dispatcher and the decorator registration itself.

## Alternatives considered

- MediatR and Wolverine.
