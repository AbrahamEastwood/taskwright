# Tasks

## 1. ServiceDefaults project

- [ ] 1.1 Create `src/backend/Taskwright.ServiceDefaults` (class library, net10.0, `FrameworkReference` to `Microsoft.AspNetCore.App`, `Npgsql` package reference) and add it to `Taskwright.sln` under the `backend` solution folder; verify `dotnet build` of the solution succeeds with zero warnings
- [ ] 1.2 Add `AddTaskwrightServiceDefaults` registering the `self` and `database` health checks (tags `ready` and `live`) and `DatabaseHealthCheck` reading `ConnectionStrings:Database` and executing `SELECT 1` over Npgsql with a short timeout; verify a targeted `dotnet build` of the project passes

## 2. API wiring

- [ ] 2.1 Reference ServiceDefaults from `Taskwright.Api`, call `AddTaskwrightServiceDefaults` and `MapTaskwrightHealthEndpoints` in `Program.cs`, mapping `/health` (ready predicate) and `/alive` (live predicate) both marked `.AllowAnonymous()`; verify a targeted `dotnet build` of the Api project passes
- [ ] 2.2 Run the API locally and verify `GET /alive` answers 200 and `GET /health` answers 503 with no database configured (no credentials used), plus 200 once a reachable `ConnectionStrings__Database` is set

## 3. Integration tests

- [ ] 3.1 Create `tests/Taskwright.Api.IntegrationTests` (xUnit, `Microsoft.AspNetCore.Mvc.Testing`, `Testcontainers.PostgreSql`) and add it to `Taskwright.sln` under a new `tests` solution folder; verify a targeted `dotnet build` of the test project passes
- [ ] 3.2 Add tests covering the `platform-health` scenarios: `/alive` returns 200; `/health` returns 200 against a Testcontainers PostgreSQL with its connection string injected; `/health` returns 503 when the configured database is unreachable; verify `dotnet test` on the test project is green when Docker is available and reports the readiness tests' outcome otherwise

## 4. Solution-level verification

- [ ] 4.1 Run `dotnet build` on `Taskwright.sln` and confirm zero warnings, and confirm no other endpoint, project or spec changed outside this change's scope (`git status` shows only the files this change owns)
