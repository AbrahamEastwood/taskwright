# AGENTS.md

Instructions for AI coding agents (GitHub Copilot, Antigravity, Kiro, Claude and others) working on Taskwright. Humans should read `CONTRIBUTING.md` and `docs/architecture/architecture.md`; this file is the short, strict version.

## Project in one paragraph

Task manager. Angular frontend (`src/frontend/taskwright-web`), .NET backend (`src/backend`), PostgreSQL through EF Core. DDD, Clean Architecture, feature slices. Bounded contexts: Identity, Workspaces, Planning, Notifications. Read `docs/architecture/architecture.md` first.

## Spec-driven development with OpenSpec

Taskwright uses [OpenSpec](https://github.com/Fission-AI/OpenSpec). Specs describe behaviour, ADRs describe architecture. Setup: `docs/setup-guide.md`.

**Before you code a story (or any change that alters behaviour):**

1. Read the GitHub issue (`#nnn`), `openspec/config.yaml`, the relevant specs in `openspec/specs/` and the ADRs in `docs/adr/`.
2. Create a change: `/opsx:propose issue-nnn-short-name` (your tool may spell it `/opsx-propose`). Every folder in `openspec/changes/` must start with `issue-XXX-`, where `XXX` is the GitHub issue ID.
3. Stop and let a human review the proposal, specs, design and tasks before implementing.
4. Implement with `/opsx:apply`, one task at a time, tests included.
5. When merged, `/opsx:archive` so the specs on main stay the source of truth.

**Rules**

- One issue is one change. Name every change folder `issue-XXX-short-name`, where `XXX` is the GitHub issue ID. Split an issue that is too large.
- Never use `us-XXX` or `US-XXX` references anywhere in the repository; reference GitHub issue IDs only (`#XXX` / `issue-XXX`).
- Small fixes, refactors and tooling work (M0 stories) do not need a change.
- Never edit `openspec/changes/archive/` by hand.
- If code and spec disagree, fix one of them in the same PR. Do not leave them diverged.
- A new architecture decision needs an ADR, not only a spec.
- Follow the dependency rule and the feature-slice layout. Architecture tests must pass.

## How to work on an issue

1. Read the whole issue: acceptance criteria, domain rules, implementation notes, tests and **out of scope**. Do exactly what it asks, nothing more.
2. Check the issue's dependencies. If a dependency is not merged, say so in the PR and stop instead of inventing a substitute.
3. Make small, focused changes on a branch named `feat/<slice>` or `fix/<slice>`. One issue per pull request.
4. Write the tests listed in the issue **before or together with** the code.
5. Run the checks below and fix everything before opening the pull request.
6. Open the pull request with the template. Link the issue (`Closes #123`). Mention every assumption you made.

If something in the issue is ambiguous or contradicts the architecture, do not guess: state the question in the pull request description and implement the most conservative reading.

## Commands

```bash
dotnet build                      # zero warnings expected
dotnet test                       # includes architecture tests and Testcontainers integration tests (needs Docker)
cd src/frontend/taskwright-web
npm ci
npm run lint
npm test -- --watch=false
```

The frontend API client is generated from the OpenAPI document. Regenerate it whenever the API changes (the script is added with issue #134; check `package.json`).

## Architecture rules (the build enforces most of them)

- Dependency rule: `Domain ← Application ← Infrastructure / Api`. Domain references nothing, not even EF Core.
- Code lives in feature slices: `Application/<Context>/<Feature>/<Slice>/` with `Command`, `Handler`, `Validator`, `Result`, and one endpoint file in `Api/<Context>/<Feature>/`.
- Bounded contexts never reference each other's entities or tables. Use ids and events.
- Invariants belong in aggregates and value objects. Prefer value objects over primitives (`TaskTitle`, not `string`). Use strongly typed IDs.
- Handlers return `Result<T>` for expected failures. Do not throw for validation or not-found.
- Queries may project straight from EF (`AsNoTracking` + `Select`); commands go through aggregates.
- One `DbContext`, one schema per context. Mapping goes in `IEntityTypeConfiguration<T>` classes in Infrastructure. Migrations are created in `Taskwright.Migrations` flow and are never applied on API startup in production.
- Errors are RFC 7807 problem details. Validation errors use an `errors` dictionary keyed by camelCase field names.
- Use ports for time, email and current user (`IClock`, ...). Never call `DateTime.UtcNow` in domain or application code.
- Domain events are raised by aggregates and dispatched through `IDomainEventDispatcher` after a successful save.

Frontend:

- Standalone components, signals, new control flow (`@if`, `@for` with `track`), functional guards and interceptors.
- Feature structure: `data-access` / `feature` / `ui` / `util`. `ui` components have inputs and outputs only. A feature never imports another feature.
- Use the generated API client. PrimeNG for UI components; Angular CDK for drag and drop.
- Every interactive element is keyboard operable and has an accessible name.

## Do not

- Add a mediator library (MediatR, Wolverine and similar). The dispatcher is hand-rolled.
- Add a new NuGet or npm dependency, framework or pattern without an ADR. Ask in the pull request.
- Change the architecture tests, lint boundary rules or CI to make a failing change pass.
- Touch files outside the scope of the issue (no drive-by refactors or reformatting).
- Commit secrets, connection strings, tokens or personal data. Configuration comes from environment variables; see `.env.example`.
- Swallow exceptions, disable analyzers or add `#pragma warning disable` to silence warnings.
- Invent endpoints or fields that are not in the issue or the OpenAPI document.

## Style

- Conventional Commits (`feat(planning): create task`).
- Follow `.editorconfig`; the build treats warnings as errors.
- English everywhere in code, comments, commits and docs. User-facing text goes through the translation mechanism once it exists.
- Prefer clear names over comments. Comment the why, not the what.

## Definition of done

See `CONTRIBUTING.md`. In short: green build with no warnings, tests for success and failure cases, architecture tests green, OpenAPI and client in sync, docs or ADR updated if needed, no secrets, PR linked to its issue and milestone.
