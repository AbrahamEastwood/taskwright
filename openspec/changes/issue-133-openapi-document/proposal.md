# Proposal

## Why

The frontend client generator (#134) and API consumers need a single, machine-readable contract derived directly from the backend endpoints so request and response types cannot drift between `.NET` and Angular. Issue: "Publish an OpenAPI document" (#133), milestone **M0 Foundation**.

## What Changes

- Register and expose ASP.NET Core's built-in OpenAPI document (`Microsoft.AspNetCore.OpenApi`) in `Taskwright.Api`, served at `/openapi/v1.json` in `Development` only (no third-party Swagger/Scalar UI package).
- Configure build-time OpenAPI document generation (`Microsoft.Extensions.ApiDescription.Server`) so `dotnet build` emits the OpenAPI JSON into a deterministic, gitignored build-artifact location (`artifacts/openapi/openapi.json`) ready for CI artifact upload (#127) and frontend client generation (#134).
- Establish and test the endpoint metadata contract so every API endpoint included in the OpenAPI document has an explicit operation name (`operationId`), feature tags, and typed request/response schemas (excluding infrastructure health probes `/health`, `/alive`, and the temporary root placeholder `GET /` from the contract).
- Document the OpenAPI endpoint path and build-time output path in `docs/setup-guide.md` (and update `docs/architecture/architecture.md` if needed).

Acceptance criteria copied from issue #133, with scope note on the CI workflow item:

- The OpenAPI document is served at a documented path in development
- Every endpoint has a name, tags matching its feature, and typed request and response schemas
- CI saves the document as a build artifact *(scope adjustment: `#133` configures deterministic build-time OpenAPI generation during `dotnet build` so CI can upload it, while the GitHub Actions workflow `.github/workflows/ci-backend.yml` itself is left to open issue `#127`)*

## Capabilities

### New Capabilities
- `platform-openapi`: machine-readable OpenAPI document publication in development, build-time contract emission, and endpoint metadata completeness for the Taskwright backend, independent of any bounded context.

### Modified Capabilities
- None. Only `platform-health` exists in `openspec/specs/`, and health probe behaviour is unchanged.

## Impact

- `Directory.Packages.props`: centrally pin `Microsoft.AspNetCore.OpenApi` and `Microsoft.Extensions.ApiDescription.Server` (matching `.NET 11` / `11.0.x`).
- `src/backend/Taskwright.Api/Taskwright.Api.csproj`: reference both packages (`Microsoft.Extensions.ApiDescription.Server` with `PrivateAssets="All"`) and configure MSBuild OpenAPI build-time generation properties.
- `src/backend/Taskwright.Api/Program.cs`: register `AddOpenApi()`, map `MapOpenApi()` in `Development` only, and exclude the skeleton `GET /` placeholder from OpenAPI description so only typed feature endpoints enter the contract.
- `tests/Taskwright.Api.IntegrationTests/`: add integration tests covering the `platform-openapi` scenarios (Development `GET /openapi/v1.json` returns `200` valid OpenAPI JSON, non-Development returns `404`, and contract completeness checks for operation names, feature tags, and typed schemas).
- `docs/setup-guide.md`: document `/openapi/v1.json` (Development) and `artifacts/openapi/openapi.json` (build output).
- ADRs that apply: **ADR 0004** (DDD, Clean Architecture, feature slices), **ADR 0009** (Minimal APIs grouped per feature, explicitly referencing `#133` and `#134`). **No new ADR needed**: uses built-in ASP.NET Core OpenAPI as directed by ADR 0009 and the issue's technical notes.
