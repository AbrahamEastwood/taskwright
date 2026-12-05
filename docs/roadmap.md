# Roadmap

Each milestone ships as a tagged release (0.1, 0.2, ...) so the project always has something to show. Every issue belongs to exactly one milestone.

| Milestone | Goal | Outcome |
| --- | --- | --- |
| **M0 Foundation** | Repo, tooling, CI, empty skeletons | Green pipeline, Pages shows a hello page, `docker compose up` starts everything, the Aspire app host runs it for development |
| **M1 Core tasks (MVP)** | Create, edit, complete, delete tasks in a project | Usable single-user task list |
| **M2 Auth & workspaces** | Accounts, login, multi-user data isolation | Safe to deploy publicly |
| **M3 Board** | Columns, drag and drop, ordering | Kanban board |
| **M4 Organisation** | Labels, priorities, due dates, subtasks, search and filters | Daily-driver features |
| **M5 Collaboration** | Members, assignment, comments, activity feed | Team use |
| **M6 Notifications & integrations** | Reminders, email, webhooks | Keeps people in the loop |
| **M7 Polish & quality** | Accessibility, performance, i18n, dark mode, E2E suite | Release candidate |
| **M8 Community & 1.0** | Docs, demo site, contributor guide, release process | Public 1.0 with a live demo (Pages, Cloud Run, Neon) |

## Scope decisions

- **In:** modular monolith with enforced boundaries, transactional outbox, .NET Aspire, demo mode, GHCR images with a self-hosting guide, ADRs for every major decision.
- **Later:** OpenTelemetry, real-time updates (SignalR), offline-first PWA, external login providers, mutation testing.
- **Out:** Nx monorepo, SQL Server support, event sourcing, separate CQRS read models.

## Status

M0 is in progress. Follow the milestones and the Project board on GitHub for live status.
