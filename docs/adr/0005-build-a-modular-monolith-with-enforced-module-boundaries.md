# ADR 0005: Build a modular monolith with enforced module boundaries

- Status: Accepted
- Date: 2026-12-05

## Context

Taskwright has distinct areas of responsibility, but a distributed system would be too much for the project's size.

## Decision

- One deployable application, split into bounded contexts that start as folders in one solution: **Identity**, **Workspaces**, **Planning** and **Notifications**.
- Contexts communicate through IDs and domain or integration events, never through shared entities.
- Architecture tests fail when one context references another context's entities or tables (US-108). This is improvement I1.

## Consequences

- The contexts stay honest and can be split into services later if needed.
- There is slightly more ceremony early on.
