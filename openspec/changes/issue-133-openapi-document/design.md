# Design

## Context

`Taskwright.Api` currently runs on `.NET 11` (`net11.0`) with Minimal APIs (`Program.cs`), health probes via `Taskwright.ServiceDefaults` (`#132`), and a template root endpoint (`GET /`). Central package management (`#122`) pins NuGet versions in `Directory.Packages.props`, and `tests/Taskwright.Api.IntegrationTests` runs xUnit tests via `WebApplicationFactory<Program>`. No feature endpoints exist yet (M1+), and `.github/workflows/ci-backend.yml` does not exist yet (`#127`).

See `proposal.md` for motivation and scope notes, and `specs/platform-openapi/spec.md` for observable requirements.

## Goals / Non-Goals

**Goals:**

- Serve the OpenAPI JSON contract at `GET /openapi/v1.json` in `Development` using ASP.NET Core's built-in OpenAPI support (`Microsoft.AspNetCore.OpenApi`), hidden (`404`) in non-development environments.
- Emit the OpenAPI JSON contract automatically during `dotnet build` to `artifacts/openapi/openapi.json` so `#127` (`ci-backend.yml`) can upload it as a build artifact and `#134` can consume it offline.
- Keep infrastructure probes (`/health`, `/alive`) and the skeleton `GET /` placeholder out of the OpenAPI contract, while establishing and verifying the metadata contract (`operationId`, feature `tags`, typed request/response schemas) for all documented endpoints.
- Document the OpenAPI development path and build artifact path in `docs/setup-guide.md`.

**Non-Goals:**

- Adding Swagger UI, Scalar, or Redoc UI packages (the user requested built-in ASP.NET Core OpenAPI JSON only).
- Adding `.github/workflows/ci-backend.yml` (left to `#127`, which will upload `artifacts/openapi/openapi.json`).
- Generating the Angular API client (left to `#134`).
- Adding business feature endpoints or RFC 7807 `IProblemDetailsService` error handling (left to `#136` and M1 stories).

## Decisions

1. **Use built-in `Microsoft.AspNetCore.OpenApi` with `AddOpenApi()` and `MapOpenApi()`.**
   - `Program.cs` registers `builder.Services.AddOpenApi()` and maps `app.MapOpenApi().AllowAnonymous()` inside `if (app.Environment.IsDevelopment())`.
   - Alternative: Swashbuckle.AspNetCore or NSwag. Rejected: issue #133's technical notes and user guidance specify built-in ASP.NET Core OpenAPI, and ADR 0009 targets first-party Minimal API tooling with minimal dependencies.
   - `.AllowAnonymous()` ensures future M2 authentication fallback policies do not block local tools or developers from reading `/openapi/v1.json` in `Development`, while `IsDevelopment()` guarantees non-development environments return `404`.

2. **Generate the build-time OpenAPI artifact with `Microsoft.Extensions.ApiDescription.Server`.**
   - `Taskwright.Api.csproj` adds a `PackageReference` to `Microsoft.Extensions.ApiDescription.Server` (`PrivateAssets="All"`), with:
     - `OpenApiGenerateDocumentsOnBuild` = `true`
     - `OpenApiDocumentsDirectory` = `$([MSBuild]::GetDirectoryNameOfFileAbove($(MSBuildProjectDirectory), Taskwright.sln))\artifacts\openapi`
     - `OpenApiGenerateDocumentsOptions` = `--file-name openapi`
   - Both `Microsoft.AspNetCore.OpenApi` and `Microsoft.Extensions.ApiDescription.Server` are pinned to matching `11.0.x` versions in `Directory.Packages.props`.
   - Using `GetDirectoryNameOfFileAbove(..., Taskwright.sln)` ensures `artifacts/openapi/openapi.json` resolves identically whether building `Taskwright.sln` or `Taskwright.Api.csproj` directly. Because `artifacts/` is already listed in `.gitignore`, builds never dirty the working tree, and `#127` can upload `artifacts/openapi/openapi.json` directly.
   - Alternative: run the API in a CI shell script and `curl /openapi/v1.json`. Rejected: slower, requires starting and tearing down a web server process, and ties build-time schema extraction to runtime environment variables.
   - Note on startup safety: `Taskwright.Api` startup does not connect to PostgreSQL (`DatabaseHealthCheck` only opens an `NpgsqlConnection` when `/health` is called), so build-time generation works offline without Docker or a database. Future startup code must preserve the ability for `Microsoft.Extensions.ApiDescription.Server` to build the host without live infrastructure (or guard DB migrations outside `Program.cs`, which ADR 0008 / `#223` already enforces via a separate migration runner).

3. **Exclude `/health`, `/alive`, and the temporary `GET /` placeholder from OpenAPI.**
   - `MapHealthChecks` endpoints (`/health`, `/alive`) are infrastructure probes excluded from API explorer metadata by default.
   - `app.MapGet("/", () => "Hello World!")` in `Program.cs` is annotated with `.ExcludeFromDescription()` so existing runtime probes against `/` continue working while preventing an untyped placeholder from entering the generated TypeScript client in `#134`.
   - Alternative: tag and keep `GET /` in OpenAPI (`WithName("GetRoot").WithTags("Platform")`). Rejected: generates a throwaway `Platform` client method in `#134` that has no product value.

4. **Endpoint metadata convention and integration test verification.**
   - Per ADR 0009, every feature slice endpoint mapped under `Api/<Context>/<Feature>/` uses feature group tags (`.WithTags("<Feature>")`), an explicit unique operation name (`.WithName("<SliceName>")`), typed request parameters/DTOs, and typed response metadata (`TypedResults` or `.Produces<T>(...)` / `.ProducesProblem(...)`).
   - `tests/Taskwright.Api.IntegrationTests` verifies:
     - `GET /openapi/v1.json` in `Development` returns `200 OK` (`application/json`), parses as JSON with `openapi`, `info`, and `paths`, and does not contain `/health`, `/alive`, or `/`.
     - `GET /openapi/v1.json` in `Production` returns `404 Not Found`.
     - Every operation in the published document has a unique non-empty `operationId`, at least one explicit tag (not the assembly default `Taskwright.Api`), typed response schemas, and a typed request body schema when accepting a payload.
     - A test-only `WebApplicationFactory` instance registering a sample Minimal API endpoint with `WithName`, `WithTags`, and typed request/response records confirms non-vacuously that typed Minimal API metadata renders accurately in `/openapi/v1.json` without adding dummy endpoints to production code.
     - The build-time artifact `artifacts/openapi/openapi.json` exists after building `Taskwright.Api` and parses as valid OpenAPI JSON matching `/openapi/v1.json`.

5. **Document paths in `docs/setup-guide.md`.**
   - Add a short note in `docs/setup-guide.md` documenting `GET /openapi/v1.json` (in `Development`) and `artifacts/openapi/openapi.json` (emitted on build).

## Risks / Trade-offs

- [Build-time document generation slows `dotnet build` slightly] → Only runs on `Taskwright.Api`; if future DI registrations require external config, `Taskwright.Api` must keep host construction environment-independent (already aligned with `#223` separate migration runner).
- [Future M1+ endpoints might omit `.WithName(...)` or `.WithTags(...)` and break `#134` codegen] → The integration test contract-completeness assertion runs against the live `Taskwright.Api` OpenAPI document on every test run, catching missing operation names, missing tags, or untyped schemas immediately.
- [`.NET 11` OpenAPI defaults to OpenAPI 3.2] → Compatible with modern OpenAPI tooling; if `#134`'s chosen generator (`ng-openapi-gen` or `openapi-typescript`) requires OpenAPI 3.0 or 3.1, `--openapi-version` can be configured in `OpenApiGenerateDocumentsOptions` during `#134` with no breaking change to endpoints.
