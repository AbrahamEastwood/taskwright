# ADR 0011: Use Angular standalone components with signals and services

- Status: Accepted
- Date: 2026-12-05

## Context

The frontend needs a modern, simple state approach that matches the feature slice structure.

## Decision

- Standalone components, signals, the new control flow, and functional guards and interceptors.
- State lives in signals and services, without a state management library.
- Per feature: `data-access`, `feature`, `ui` and `util`. `ui` cannot import `data-access`, and features cannot import other features directly. This is enforced by lint (`eslint-plugin-boundaries`).
- Strict mode and ESLint are on from the start (US-005).

## Consequences

- Less boilerplate and fewer dependencies.
- Nx was ruled out (I8), so boundaries rely on ESLint rules.
