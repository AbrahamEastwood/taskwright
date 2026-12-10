# ADR 0015: Host the live demo on GitHub Pages, Cloud Run and Neon

- Status: Accepted
- Date: 2026-12-05

## Context

The project wants a public live demo that costs little to run.

## Decision

- Frontend on GitHub Pages, API on Google Cloud Run, PostgreSQL on Neon.
- GitHub Actions deploys to Cloud Run with workload identity federation, without long-lived keys (#232).
- The Neon connection string is stored as a secret (#233).
- The app shows a notice while the backend wakes up (#234) and falls back to demo mode with mocked data when the API is unreachable (#235, improvement I5).
- The demo database is reset on a schedule, and demo accounts are rate limited and send no email (#236).

## Consequences

- The demo is cheap and the Pages site always shows something useful.
- Scale-to-zero hosting causes slow first requests, which the wake-up notice addresses.
- The project stays on PostgreSQL and does not move to SQL Server or Azure.
