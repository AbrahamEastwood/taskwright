# Taskwright

An open source task manager built as a showcase of clean, maintainable architecture: **Angular** frontend, **.NET** backend, **PostgreSQL** with EF Core. Domain-driven design, Clean Architecture and feature slices, on both sides of the wire.

> **Status: pre-alpha.** The project is being built milestone by milestone (see the [roadmap](docs/roadmap.md)). Expect breaking changes until 1.0.

[![CI backend](https://github.com/OWNER/taskwright/actions/workflows/ci-backend.yml/badge.svg)](https://github.com/OWNER/taskwright/actions/workflows/ci-backend.yml)
[![CI frontend](https://github.com/OWNER/taskwright/actions/workflows/ci-frontend.yml/badge.svg)](https://github.com/OWNER/taskwright/actions/workflows/ci-frontend.yml)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

## Why Taskwright?

- **A real, usable task manager**: projects, tasks, subtasks, labels, board view, collaboration, notifications.
- **A reference for clean architecture**: aggregates that protect invariants, value objects instead of primitives, domain events, a transactional outbox, architecture tests that fail the build when a boundary is crossed.
- **Easy to run and easy to contribute to**: one command for development, one command for self-hosting, every decision recorded as an ADR.

## Features

Planned per milestone (full detail in [docs/roadmap.md](docs/roadmap.md)):

| Milestone | Highlights |
| --- | --- |
| M1 Core tasks | Projects, create/edit/complete/delete tasks |
| M2 Auth & workspaces | Accounts, login, data isolation |
| M3 Board | Kanban columns, drag and drop |
| M4 Organisation | Labels, priorities, due dates, subtasks, search and filters |
| M5 Collaboration | Members, assignment, comments, activity feed |
| M6 Notifications & integrations | Reminders, email, webhooks |
| M7 Polish & quality | Accessibility, i18n (Dutch and English), dark mode |
| M8 Community & 1.0 | Docs, live demo, release process |

## Tech stack

| Area | Choice |
| --- | --- |
| Backend | .NET, Minimal APIs, hand-rolled command/query handlers with decorators |
| Persistence | PostgreSQL, EF Core (Npgsql), one `DbContext` with a schema per bounded context |
| Frontend | Angular (standalone components, signals), PrimeNG, Angular CDK drag and drop |
| Dev orchestration | .NET Aspire |
| Self-hosting | Docker Compose, multi-arch images on GHCR |
| Quality | xUnit, Testcontainers, architecture tests, Playwright, ESLint with boundary rules |

## Quick start

Requirements: the .NET SDK version used by the repo, Node.js 22 and Docker.

### Development (Aspire)

```bash
dotnet run --project src/backend/Taskwright.AppHost
```

This starts PostgreSQL in a container, runs the migrations, starts the API and the Angular dev server, and opens the Aspire dashboard with logs, traces and health.

### Self-hosting (Docker Compose)

```bash
cp .env.example .env     # review every value, set real secrets
docker compose up -d
```

No .NET SDK is needed. See [docs/self-hosting.md](docs/self-hosting.md) for upgrades, backups and reverse proxy setup.

### Frontend only

```bash
cd src/frontend/taskwright-web
npm ci
npm start
```

## Live demo

A demo runs on GitHub Pages with an API on Google Cloud Run and a Neon PostgreSQL database. The first request may take a few seconds while the backend wakes up. If the API is unreachable, the site falls back to a demo mode with mocked data. The demo database is reset on a schedule: do not store anything you care about there.

## Project layout

```
src/backend/     .NET solution (Domain, Application, Infrastructure, Api, Aspire)
src/frontend/    Angular workspace (taskwright-web)
tests/           unit, integration, architecture and end-to-end tests
docs/            architecture, ADRs, roadmap, self-hosting
```

Read [docs/architecture/architecture.md](docs/architecture/architecture.md) before your first change, and browse [docs/adr](docs/adr) for the reasoning behind the big decisions.

## Contributing

Contributions are welcome. Start with [CONTRIBUTING.md](CONTRIBUTING.md) and look for issues labelled `good first issue`. By taking part you agree to the [Code of Conduct](CODE_OF_CONDUCT.md). AI coding agents are welcome too, as long as they follow [AGENTS.md](AGENTS.md).

## Security

Please report vulnerabilities privately as described in [SECURITY.md](SECURITY.md).

## License

[MIT](LICENSE)
