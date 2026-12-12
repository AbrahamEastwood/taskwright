# Design

## Context

See [proposal.md](proposal.md) for motivation and scope. Currently, `Taskwright.sln` references four `.NET` projects under `src/backend/` (`Taskwright.Domain`, `Taskwright.Application`, `Taskwright.Infrastructure`, `Taskwright.Api`). Each `.csproj` independently declares `<TargetFramework>net10.0</TargetFramework>`, `<ImplicitUsings>enable</ImplicitUsings>`, and `<Nullable>enable</Nullable>`. None of the projects currently declare `<PackageReference>` items or `<TreatWarningsAsErrors>`.

Future milestones will also add projects under `tests/` (`Taskwright.Domain.Tests`, `Taskwright.Application.Tests`, `Taskwright.Api.IntegrationTests`, `Taskwright.ArchitectureTests`) as well as `Taskwright.AppHost`, `Taskwright.ServiceDefaults`, and `Taskwright.Migrations` under `src/backend/`.

## Goals / Non-Goals

**Goals:**
- Centralize NuGet package version management in a single `Directory.Packages.props` at the repository root.
- Centralize shared compiler and build defaults (`TargetFramework`, `Nullable`, `ImplicitUsings`, `TreatWarningsAsErrors`) in `Directory.Build.props` at the repository root.
- Remove duplicated settings from all existing `.csproj` files so every project inherits consistent defaults.
- Ensure `dotnet restore` and `dotnet build` succeed with zero warnings and zero errors across `Taskwright.sln`.

**Non-Goals:**
- Adding `.editorconfig`, Roslyn analyzers, or `EnforceCodeStyleInBuild` (scoped to #123).
- Adding NuGet packages to any project (none are needed yet).
- Adding CI workflows or modifying `.github/dependabot.yml` (Dependabot is already configured for `nuget` at `/`).

## Decisions

### 1. Place `Directory.Build.props` and `Directory.Packages.props` at the repository root
- **Decision:** Place both files in the repository root (`/Directory.Build.props` and `/Directory.Packages.props`).
- **Rationale:** Matches `docs/architecture/architecture.md` (Section 2, Repository structure) and `.github/dependabot.yml` (`package-ecosystem: nuget`, `directory: "/"`). Root placement covers both `src/backend/**` and future `tests/**` projects automatically.
- **Alternative considered:** Placing them inside `src/backend/`. Rejected because `tests/` sits outside `src/backend/` and would not inherit them without extra imports, and Dependabot is already pointed at `/`.

### 2. Centralize `<TargetFramework>` alongside `<Nullable>`, `<ImplicitUsings>`, and `<TreatWarningsAsErrors>`
- **Decision:** Set `<TargetFramework>net10.0</TargetFramework>`, `<ImplicitUsings>enable</ImplicitUsings>`, `<Nullable>enable</Nullable>`, and `<TreatWarningsAsErrors>true</TreatWarningsAsErrors>` in `Directory.Build.props`, and remove those duplicated elements from the four `.csproj` files.
- **Rationale:** Keeps all projects on the same target framework and compiler settings by default while still allowing individual projects to override `<TargetFramework>` if ever needed (e.g., multi-targeting or tools). `net10.0` matches the target framework currently used across all four `.csproj` files.
- **Alternative considered:** Leaving `<TargetFramework>net10.0</TargetFramework>` duplicated in each `.csproj`. Rejected because centralizing it avoids version drift when new projects are added.

### 3. Enable Central Package Management with an empty `<ItemGroup>` in `Directory.Packages.props`
- **Decision:** Set `<ManagePackageVersionsCentrally>true</ManagePackageVersionsCentrally>` in `<PropertyGroup>` and include an empty `<ItemGroup />` (with a brief XML comment for future `<PackageVersion>` entries) in `Directory.Packages.props`.
- **Rationale:** No project currently has any `<PackageReference>`, and #122 does not introduce any packages. Having `<ManagePackageVersionsCentrally>true</ManagePackageVersionsCentrally>` active ensures MSBuild immediately rejects any future `<PackageReference Include="..." Version="..." />` in a `.csproj` (error `NU1008`), enforcing the acceptance criterion automatically.
- **Alternative considered:** Adding placeholder packages early. Rejected to avoid introducing unapproved dependencies outside story scope.

## Risks / Trade-offs

- **Existing or future compiler warnings fail the build** → Verified `Taskwright.sln` currently builds with 0 warnings; enabling `TreatWarningsAsErrors` early keeps future slices clean from day one.
- **MSBuild property caching / IDE reload after moving `<TargetFramework>`** → Run a clean `dotnet restore` and `dotnet build --no-incremental` during verification to confirm MSBuild resolves all properties cleanly without `.csproj` overrides.
