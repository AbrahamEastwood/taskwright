# Proposal

## Why

The .NET solution (`Taskwright.sln`, created in #121) currently duplicates `<Nullable>`, `<ImplicitUsings>`, and `<TargetFramework>` across four `.csproj` files, does not enforce warnings as errors globally, and has no central NuGet version management. Adding `Directory.Build.props` and `Directory.Packages.props` at the repository root establishes one source of truth for compiler settings and NuGet package versions before any backend packages or test projects are added, and enables Dependabot (#130) to manage NuGet updates centrally.

- **Issue:** [#122](https://github.com/AbrahamEastwood/taskwright/issues/122)
- **Milestone:** `M0 Foundation` (Epic A: Foundation)
- **Depends on:** #121 (closed and merged)

### Acceptance Criteria (from #122, unchanged)

- [ ] `Directory.Packages.props` defines all NuGet versions and no csproj contains a `Version` attribute
- [ ] `Directory.Build.props` enables nullable reference types, implicit usings and warnings as errors
- [ ] The solution restores and builds cleanly

## What Changes

- Add `Directory.Build.props` at the repository root enabling `<Nullable>enable</Nullable>`, `<ImplicitUsings>enable</ImplicitUsings>`, `<TreatWarningsAsErrors>true</TreatWarningsAsErrors>`, and shared `<TargetFramework>net10.0</TargetFramework>`.
- Add `Directory.Packages.props` at the repository root enabling `<ManagePackageVersionsCentrally>true</ManagePackageVersionsCentrally>` with an empty `<ItemGroup>` ready for future `<PackageVersion>` entries (no NuGet packages are currently referenced by the solution).
- Remove redundant `<TargetFramework>`, `<Nullable>`, and `<ImplicitUsings>` properties from the existing backend `.csproj` files (`Taskwright.Domain`, `Taskwright.Application`, `Taskwright.Infrastructure`, `Taskwright.Api`) so they inherit cleanly from `Directory.Build.props`.

## Capabilities

### New Capabilities
<!-- None: pure build and tooling configuration (`skip_specs: true` in `.openspec.yaml`). Per `openspec/config.yaml`, tooling and build choices do not belong in behavior specs. -->

### Modified Capabilities
<!-- None. -->

## ADRs

- **Applicable ADRs:**
  - [ADR 0004](../../../docs/adr/0004-use-ddd-clean-architecture-and-feature-slices.md): Establishes the four-layer .NET backend (`Domain`, `Application`, `Infrastructure`, `Api`) whose projects inherit these shared MSBuild properties.
  - [ADR 0005](../../../docs/adr/0005-build-a-modular-monolith-with-enforced-module-boundaries.md): Keeps all bounded contexts in one solution governed by these root props files.
- **New ADR needed?** No. `Directory.Build.props` and `Directory.Packages.props` are standard .NET SDK build configuration already documented in `docs/architecture/architecture.md` and `CONTRIBUTING.md`, introducing no new framework, library, boundary, or architectural pattern.

## Impact

- **Repository root:** Adds `Directory.Build.props` and `Directory.Packages.props`.
- **Backend projects:** Simplifies `src/backend/Taskwright.Domain/Taskwright.Domain.csproj`, `src/backend/Taskwright.Application/Taskwright.Application.csproj`, `src/backend/Taskwright.Infrastructure/Taskwright.Infrastructure.csproj`, and `src/backend/Taskwright.Api/Taskwright.Api.csproj`.
- **CI / Dependabot:** Unblocks #123 (`.editorconfig` and analyzers) and supports `.github/dependabot.yml` (#130) for `package-ecosystem: nuget` at `/`.
- **Frontend / Runtime API:** No impact on `src/frontend/taskwright-web`, runtime endpoints, or database schemas.
