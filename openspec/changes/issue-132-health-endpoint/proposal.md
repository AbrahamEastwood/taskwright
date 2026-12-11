# Proposal

## Why

Orchestrators (Docker Compose, Cloud Run, Aspire) start, route and restart the API based on health probes. The API currently exposes nothing they can call, which blocks US-007 (single-command local stack, #126) and the Cloud Run deployment path in ADR 0015. Issue: [US-013] "Expose a health check endpoint" (#132), milestone **M0 Foundation**.

## What Changes

- The API exposes `GET /health`: returns 200 when the API itself and the PostgreSQL database are reachable, and a non-200 status (503) when either is not.
- The API exposes `GET /alive`: returns 200 as long as the process is running, without checking the database.
- Both endpoints are reachable without credentials once authentication exists (excluded from authentication from day one).
- Health endpoints are provided through a new `Taskwright.ServiceDefaults` project wired into `Taskwright.Api` (per the story's technical note), so the later ServiceDefaults story (US-102, #221) extends the same project instead of creating a duplicate one. Overlap flag: story #221 is still open and will arrive on top of this project; this change keeps ServiceDefaults minimal and health-only to leave room for it.
- A database health check verifies PostgreSQL connectivity by opening a connection with the configured connection string and executing a trivial query.
- Tests: the repo's conventions (AGENTS.md "write the tests listed in the issue together with the code"; CONTRIBUTING's test table maps endpoint changes to API integration tests) require endpoint tests, and no test project exists yet. Choice made: add one minimal project `tests/Taskwright.Api.IntegrationTests` covering this health slice only (xUnit, `WebApplicationFactory`, Testcontainers PostgreSQL). It does not implement the architecture tests of story US-012 (#131), which keeps that story's scope intact.

Acceptance criteria copied from the story, unchanged:

- GET /health returns 200 when the API and database are reachable
- GET /alive returns 200 when the process is running
- Endpoints are excluded from authentication and appear in the Aspire dashboard

Two criteria need a scope note rather than a change:

- "Excluded from authentication": no authentication exists yet (M2, US-034). This change marks both endpoints anonymous and states the exclusion as spec behaviour, so the auth story must keep it true.
- "Appear in the Aspire dashboard": `Taskwright.AppHost` does not exist yet, so the criterion cannot be demonstrated in this change. The endpoints are exposed under the standard paths (`/health`, `/alive`) that the Aspire health view polls; making them show up in the dashboard belongs to the still-open stories US-006 (#125, run the stack through the app host), US-101 (#220, create `Taskwright.AppHost`) and US-103 (#222, follow logs and health of every part). This limit is stated here and will be repeated in the pull request.

## Capabilities

### New Capabilities
- `platform-health`: process liveness and API-plus-database readiness probes for the Taskwright backend, independent of any bounded context.

### Modified Capabilities
- None. `openspec/specs/` is empty; this is the first behavioural spec.

## Impact

- New projects: `src/backend/Taskwright.ServiceDefaults` (health checks; logging/resilience stay with US-102) and `tests/Taskwright.Api.IntegrationTests`; both are added to `Taskwright.sln`.
- `src/backend/Taskwright.Api/Program.cs` calls the ServiceDefaults extension methods.
- New NuGet references: `Npgsql` in ServiceDefaults (already decided by ADR 0007); `xunit`, `Microsoft.AspNetCore.Mvc.Testing`, `Testcontainers.PostgreSql`, `Microsoft.Extensions.Diagnostics.HealthChecks` (if not covered by the shared framework) in the test project. Central package management (US-003, #122) is not merged yet, so versions are pinned in the project files and move into `Directory.Packages.props` with that story.
- ADRs that apply: 0007 (PostgreSQL access), 0009 (Minimal APIs), 0014 (Aspire development stack, ServiceDefaults owns health checks), 0015 (Cloud Run routing relies on health endpoints). No new ADR: no new framework, library family or boundary decision is introduced beyond those ADRs; reviewers should confirm.
