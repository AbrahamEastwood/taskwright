# Taskwright: Architecture

Taskwright is an open source task manager (MIT). Angular frontend, .NET backend, PostgreSQL with EF Core (Npgsql). DDD, Clean Architecture, feature slices.

---

## 1. Architecture overview

### 1.1 Principles

- **Dependency rule:** Domain ← Application ← Infrastructure/Api. Inner layers never reference outer layers.
- **Feature slices:** code is grouped by feature (CreateTask, MoveTask, ...), not by technical type. Each slice owns its request, handler, validator, endpoint and tests.
- **DDD:** aggregates protect invariants, value objects replace primitives, domain events describe what happened.
- **Same shape front and back:** feature folders on both sides, named the same.

### 1.2 Backend layers (.NET)

| Layer | Contains | References |
| --- | --- | --- |
| **Domain** | Aggregates, entities, value objects, domain events, domain services, repository interfaces, strongly typed IDs | nothing |
| **Application** | Feature slices: commands, queries, handlers, validators, DTOs, ports (interfaces for email, clock, current user), pipeline behaviors | Domain |
| **Infrastructure** | EF Core DbContext, configurations, migrations, repositories, identity, email, outbox | Application, Domain |
| **Api** | Minimal API endpoints (one file per slice), DI composition, middleware, OpenAPI | Application, Infrastructure |

### 1.3 Bounded contexts (start as folders in one solution)

1. **Identity**: users, registration, login, profile.
2. **Workspaces**: workspaces, membership, roles, invitations.
3. **Planning**: projects, boards, columns, tasks, subtasks, labels, comments, attachments, due dates.
4. **Notifications**: reminders, activity feed.

Contexts talk to each other through IDs and domain/integration events, never through shared entities.

### 1.4 Core aggregates (Planning)

- **Project** (root): name, key, archived flag, board columns (entities), membership references.
- **TaskItem** (root): `TaskId`, `ProjectId`, title, description, status/column, priority, due date, assignee, labels, subtasks (entities), comments (entities), ordering rank.
- **Label**: per project, name and color.

Value objects: `TaskTitle`, `DueDate`, `Priority`, `Rank`, `EmailAddress`, `Color`. Example invariants: title not empty and max 200 chars; a subtask cannot have subtasks; an archived project accepts no new tasks; a task can only move to a column of its own project.

Domain events: `TaskCreated`, `TaskMoved`, `TaskAssigned`, `TaskCompleted`, `CommentAdded`, `DueDateChanged`.

### 1.5 Application layer inside a slice

```
Application/Planning/Tasks/CreateTask/
  CreateTaskCommand.cs
  CreateTaskHandler.cs
  CreateTaskValidator.cs
  CreateTaskResult.cs
Api/Planning/Tasks/CreateTaskEndpoint.cs
```

- Commands change state, queries read. Queries may bypass the aggregates and project straight from EF (`AsNoTracking` + `Select`) for speed.
- Handlers return a `Result<T>` (no exceptions for expected failures).
- Cross-cutting pipeline: validation, logging, transaction/unit of work, authorization.
- Dispatcher: hand-rolled (decided). Small handler interfaces plus decorators for validation, logging, transactions and authorization.

### 1.6 Persistence (EF Core + PostgreSQL)

- One `DbContext` per bounded context or one with schemas per context (`planning.Tasks`, `identity.Users`).
- Mapping through `IEntityTypeConfiguration<T>` classes next to the aggregate's infrastructure code.
- Strongly typed IDs and value objects via value converters.
- Optimistic concurrency with a `xmin` column on aggregates.
- Migrations live in Infrastructure; applied by a separate migration runner, not on API startup in production.
- Unit of work = `SaveChanges`; domain events dispatched after a successful save.

### 1.7 Frontend layers (Angular)

- Standalone components, signals, new control flow, functional guards and interceptors.
- Per feature: `data-access` (API clients and state), `feature` (smart/routed components), `ui` (dumb components), `util` (helpers).
- Dependency rule enforced by lint (`eslint-plugin-boundaries` or Nx module boundaries): `ui` can't import `data-access`, features can't import other features directly.
- Generated API client from the OpenAPI spec so contracts can't drift.

### 1.8 Quality guardrails

- Architecture tests (NetArchTest or ArchUnitNET) enforce the dependency rule.
- Test pyramid: domain unit tests, handler tests, API integration tests with Testcontainers (real PostgreSQL), Angular component tests, a few Playwright E2E flows.
- Conventional commits, trunk-based development, PR template, required CI checks.

---

## 2. Repository structure

```
taskwright/
├─ .github/
│  ├─ workflows/
│  │  ├─ ci-backend.yml
│  │  ├─ ci-frontend.yml
│  │  ├─ deploy-pages.yml        (Angular build to GitHub Pages)
│  │  ├─ deploy-demo-api.yml     (API image to Google Cloud Run)
│  │  ├─ release.yml             (tags, changelog, images on GHCR)
│  │  └─ codeql.yml
│  ├─ ISSUE_TEMPLATE/
│  ├─ PULL_REQUEST_TEMPLATE.md   (asks: does this need an ADR?)
│  └─ dependabot.yml
├─ docs/
│  ├─ architecture/              (this doc, C4 diagrams)
│  ├─ adr/                       (architecture decision records)
│  ├─ self-hosting.md
│  └─ roadmap.md
├─ src/
│  ├─ backend/
│  │  ├─ Taskwright.AppHost/           (.NET Aspire: PostgreSQL, API, web)
│  │  ├─ Taskwright.ServiceDefaults/   (health checks, logging, resilience)
│  │  ├─ Taskwright.Domain/
│  │  │  ├─ Identity/
│  │  │  ├─ Workspaces/
│  │  │  ├─ Planning/                  (Projects, Tasks, Labels)
│  │  │  └─ SharedKernel/
│  │  ├─ Taskwright.Application/
│  │  │  ├─ Identity/
│  │  │  ├─ Workspaces/
│  │  │  ├─ Planning/
│  │  │  │  ├─ Tasks/                  (CreateTask, MoveTask, GetTask, ...)
│  │  │  │  └─ Projects/
│  │  │  └─ Abstractions/              (handler interfaces, decorators)
│  │  ├─ Taskwright.Infrastructure/
│  │  │  ├─ Persistence/               (DbContext, schemas, configurations)
│  │  │  ├─ Identity/                  (ASP.NET Core Identity)
│  │  │  └─ Messaging/                 (outbox, email)
│  │  ├─ Taskwright.Migrations/        (migration runner)
│  │  └─ Taskwright.Api/
│  │     ├─ Planning/ Identity/ Workspaces/   (Minimal API endpoints per slice)
│  │     ├─ Dockerfile
│  │     └─ Program.cs
│  └─ frontend/
│     └─ taskwright-web/
│        └─ src/app/
│           ├─ core/        (auth, http, config, demo mode)
│           ├─ shared/      (PrimeNG wrappers, pipes, utils)
│           └─ features/
│              ├─ auth/ projects/ tasks/ board/ settings/
│              └─ each: data-access/ feature/ ui/ util/
├─ tests/
│  ├─ Taskwright.Domain.Tests/
│  ├─ Taskwright.Application.Tests/
│  ├─ Taskwright.Api.IntegrationTests/   (Testcontainers, real PostgreSQL)
│  ├─ Taskwright.ArchitectureTests/      (layers, module boundaries, schemas)
│  └─ e2e/                               (Playwright)
├─ docker-compose.yml        (api + postgres + web, for self-hosters)
├─ .env.example
├─ Directory.Build.props
├─ Directory.Packages.props  (central package management)
├─ .editorconfig
├─ Taskwright.sln
└─ CONTRIBUTING.md  CODE_OF_CONDUCT.md  SECURITY.md  LICENSE  README.md
```

---

## 3. GitHub Pages deployment workflow

GitHub Pages hosts only the Angular build. If your repo name differs from `taskwright`, change the `--base-href` value below to match it (for example `/taskwright-app/`).

```yaml
# .github/workflows/deploy-pages.yml
name: Deploy frontend to Pages
on:
  push:
    branches: [main]
    paths: ['src/frontend/**']
  workflow_dispatch:

permissions:
  contents: read
  pages: write
  id-token: write

concurrency:
  group: pages
  cancel-in-progress: true

jobs:
  build:
    runs-on: ubuntu-latest
    defaults:
      run:
        working-directory: src/frontend/taskwright-web
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-node@v4
        with:
          node-version: 22
          cache: npm
          cache-dependency-path: src/frontend/taskwright-web/package-lock.json
      - run: npm ci
      - run: npm test -- --watch=false --browsers=ChromeHeadless
      - run: npx ng build --configuration production --base-href /taskwright/
      - run: cp dist/taskwright-web/browser/index.html dist/taskwright-web/browser/404.html
      - uses: actions/upload-pages-artifact@v3
        with:
          path: src/frontend/taskwright-web/dist/taskwright-web/browser

  deploy:
    needs: build
    runs-on: ubuntu-latest
    environment:
      name: github-pages
      url: ${{ steps.deployment.outputs.page_url }}
    steps:
      - id: deployment
        uses: actions/deploy-pages@v4
```

In the repo settings, set Pages source to **GitHub Actions**. Check the exact output folder of your Angular version after the first build.
