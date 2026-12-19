# Design

## Context

The backend at `src/backend` is the initial repository skeleton: four projects (Domain, Application, Infrastructure, Api) with a hello-world `Program.cs`, no persistence wiring, no ServiceDefaults, no AppHost and no test projects. ADR 0014 assigns health checks to `Taskwright.ServiceDefaults`; ADR 0007 fixes PostgreSQL; ADR 0009 fixes Minimal APIs. Central package management (#122) is in place, so package versions are declared once in `Directory.Packages.props`.

## Goals / Non-Goals

**Goals:**

- Standard readiness/liveness endpoints at `/health` and `/alive`, provided through `Taskwright.ServiceDefaults` as the story's technical note requires.
- Readiness that reflects real PostgreSQL connectivity.
- Integration tests for both probes, including the database-reachable case.

**Non-Goals:**

- The rest of the ServiceDefaults story (#221): service discovery, resilience, OpenTelemetry export and logging conventions. This change creates the project with health checks only; #221 extends it.
- AppHost orchestration and Aspire dashboard registration (#125, #220, #222).
- EF Core `DbContext` wiring and migrations (later stories). The database check talks to PostgreSQL directly, so it keeps working unchanged once EF Core arrives.
- Authentication itself (M2). Only the anonymous marking of the two endpoints belongs here.

## Decisions

1. **Create `Taskwright.ServiceDefaults` as a class library** (`net11.0`, `FrameworkReference` to `Microsoft.AspNetCore.App`) holding extension methods `AddTaskwrightServiceDefaults` (health-check registration) and `MapTaskwrightHealthEndpoints` (endpoint mapping). `Taskwright.Api` calls both from `Program.cs`. Alternative: put the mapping straight in `Program.cs`. Rejected because ADR 0014 names ServiceDefaults as the owner of health checks, and the AppHost/compose stories must not have to re-implement them.

2. **Use ASP.NET Core health checks with tags.** One trivial `self` check and one `database` check, both tagged `ready`, plus a liveness tag for `/alive`, exposed via `MapHealthChecks("/health", predicate: ready)` and `MapHealthChecks("/alive", predicate: live)`. This is the pattern Aspire's dashboard and Cloud Run expect at those paths; the health-check middleware turns aggregate failures into 503 without custom status code mapping. Alternative: hand-written minimal endpoints that open a connection inline. Rejected: loses tags, response payload and 503 semantics for free, and diverges from ADR 0014's stack.

3. **`DatabaseHealthCheck` opens an `NpgsqlConnection` with the configured connection string and executes `SELECT 1`.** Connection string source: `ConnectionStrings:Database` (`ConnectionStrings__Database` in environment variables), matching the compose/Aspire conventions of the later stack stories. EF Core's `AddDbContext` check is not available yet and would tie readiness to migration state, which is wrong for an API that starts before the migration runner finishes. The check uses a short command timeout so readiness answers fast.

4. **Both endpoints are marked anonymous** (`.AllowAnonymous()` on the endpoint conventions, plus `RequireAuthorization` never applied to them). That records the exclusion now and keeps it true once the M2 auth middleware protects every other route.

5. **New integration test project `tests/Taskwright.Api.IntegrationTests`** (xUnit, `WebApplicationFactory` on `Taskwright.Api`). Tests: `/alive` returns 200; `/health` returns 200 against a Testcontainers PostgreSQL with its connection string injected; `/health` returns 503 when the configured database is unreachable (connection string pointed at an unused local address so failure is fast). The unreachable-database test sits in its own class so it runs without Docker. The Testcontainers test detects a missing Docker daemon and fails with a clear message rather than being skipped, so CI (#8) cannot silently lose the readiness case. Package versions live in `Directory.Packages.props`. No architecture-test edits: that project arrives with story #131.

6. **Solution layout.** ServiceDefaults nests under the existing `backend` solution folder next to the Api project; the test project goes into a new `tests` solution folder, matching the structure in `docs/architecture/architecture.md`.

## Risks / Trade-offs

- [Two stories touch the same project] Story #221 will extend ServiceDefaults. → This change keeps the project minimal and its extension methods health-focused, so #221 adds to it rather than replacing anything.
- [Direct Npgsql dependency in ServiceDefaults duplicates the EF Core provider] → Both come from the ADR 0007 stack; central package management (#122) pins the version once in `Directory.Packages.props`.
- [Readiness adds one database round trip per poll] → Probes are the only consumers and the query is trivial; acceptable for compose/Cloud Run/Aspire poll rates.
- [Unreachable-database test can hang on slow timeouts] → The test connection string points at a local address that refuses connections immediately and sets a short connection timeout.

## Migration Plan

Additive only: new project, new endpoints, new tests. Deployments that already probe the API keep working because `/` is untouched. Rollback is reverting the merge.

## Open Questions

None blocking. Whether the Aspire AppHost should additionally register `.WithHealthCheck("/health")` is decided by stories #220 and #222, not here.
