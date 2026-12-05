# ADR 0012: Use PrimeNG for UI and Angular CDK for drag and drop

- Status: Accepted
- Date: 2026-12-05

## Context

The app needs a full set of accessible UI components and drag and drop for the board.

## Decision

- PrimeNG is the UI library, wrapped in `shared/` where useful.
- Angular CDK drag and drop is used for the board (US-050).
- Moving a task must also be possible with a keyboard-accessible menu (US-052).
- The visual theme is defined in ADR 0016.

## Consequences

- Many ready-made components, consistent with the accessibility goal (WCAG 2.2 AA).
- The project depends on PrimeNG's theming and release cycle.
