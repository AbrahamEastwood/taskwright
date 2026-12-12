# ADR 0013: Publish domain events through a transactional outbox

- Status: Accepted
- Date: 2026-12-05

## Context

Notifications, the activity feed and webhooks react to domain events, and those events must not be lost.

## Decision

- Domain events are written to an outbox table in the same transaction as the aggregate change (#229).
- A background processor delivers them at least once, with retries, exponential backoff and a dead-letter record (#230).
- Handlers are idempotent, so duplicates do no harm (#208).
- This is improvement I2.

## Consequences

- No lost events and no distributed transactions.
- An extra table and a background worker have to be operated and tested.
