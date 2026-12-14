# Tasks

## 1. Central package pinning and build-time OpenAPI configuration

- [x] 1.1 Pin matching `.NET 11` (`11.0.x`) versions of `Microsoft.AspNetCore.OpenApi` and `Microsoft.Extensions.ApiDescription.Server` in `Directory.Packages.props` and verify NuGet restore succeeds via `dotnet restore Taskwright.sln`
- [x] 1.2 Reference `Microsoft.AspNetCore.OpenApi` and `Microsoft.Extensions.ApiDescription.Server` (`PrivateAssets="All"`) in `src/backend/Taskwright.Api/Taskwright.Api.csproj`, configure `OpenApiGenerateDocumentsOnBuild`, `OpenApiDocumentsDirectory` (`artifacts/openapi`), and `OpenApiGenerateDocumentsOptions` (`--file-name openapi`), and verify `dotnet build` succeeds with zero warnings and emits `artifacts/openapi/openapi.json` without modifying tracked files (`git status`)

## 2. API OpenAPI endpoint and contract boundary

- [x] 2.1 Update `src/backend/Taskwright.Api/Program.cs` to register `builder.Services.AddOpenApi()`, map `app.MapOpenApi().AllowAnonymous()` only when `app.Environment.IsDevelopment()`, and mark the temporary `GET /` placeholder `.ExcludeFromDescription()`; verify `dotnet build src/backend/Taskwright.Api/Taskwright.Api.csproj` passes with zero warnings and `GET /openapi/v1.json` returns 200 JSON in `Development`

## 3. Integration tests for OpenAPI contract and emission

- [x] 3.1 Add `OpenApiDocumentTests` to `tests/Taskwright.Api.IntegrationTests` verifying: `GET /openapi/v1.json` returns `200 OK` (`application/json`) with valid OpenAPI JSON in `Development` (and `/health`, `/alive`, `/` are excluded); `GET /openapi/v1.json` returns `404 Not Found` in `Production`; every operation in the document has a unique non-empty `operationId`, at least one non-default feature tag, and typed schemas; and a test-only Minimal API endpoint registered via `IStartupFilter` with `.WithName`, `.WithTags`, and typed request/response records renders its full schema in `/openapi/v1.json`; verify `dotnet test --filter FullyQualifiedName~OpenApi` passes
- [x] 3.2 Add a verification test (or assertion in `OpenApiDocumentTests`) confirming `artifacts/openapi/openapi.json` is emitted on build and matches the JSON contract served at `GET /openapi/v1.json`, and verify `dotnet test` passes

## 4. Documentation and solution-level verification

- [x] 4.1 Document the Development OpenAPI endpoint (`GET /openapi/v1.json`) and build-time artifact output (`artifacts/openapi/openapi.json`) in `docs/setup-guide.md`, and verify the documented paths match the project configuration
- [x] 4.2 Run `dotnet build Taskwright.sln` (zero warnings) and `dotnet test Taskwright.sln` (all tests green when Docker is running; report Docker-dependent readiness test status otherwise), and confirm `git status` shows only files within `#133` scope
