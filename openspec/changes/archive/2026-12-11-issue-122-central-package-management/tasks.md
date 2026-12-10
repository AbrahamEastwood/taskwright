# Tasks

## 1. Shared Build and Package Configuration

- [x] 1.1 Create `Directory.Build.props` at the repository root enabling `<TargetFramework>net10.0</TargetFramework>`, `<ImplicitUsings>enable</ImplicitUsings>`, `<Nullable>enable</Nullable>`, and `<TreatWarningsAsErrors>true</TreatWarningsAsErrors>`; verify with `dotnet msbuild Taskwright.sln -getProperty:Nullable -getProperty:ImplicitUsings -getProperty:TreatWarningsAsErrors` (or inspecting evaluated properties on a project) that all three evaluate to `enable` / `true`.
- [x] 1.2 Create `Directory.Packages.props` at the repository root with `<ManagePackageVersionsCentrally>true</ManagePackageVersionsCentrally>` and an empty `<ItemGroup>` for future `<PackageVersion>` entries; verify `dotnet restore Taskwright.sln` completes without errors and recognizes central package management.

## 2. Project File Cleanup

- [x] 2.1 Remove duplicated `<TargetFramework>`, `<ImplicitUsings>`, and `<Nullable>` properties from `src/backend/Taskwright.Domain/Taskwright.Domain.csproj`, `src/backend/Taskwright.Application/Taskwright.Application.csproj`, `src/backend/Taskwright.Infrastructure/Taskwright.Infrastructure.csproj`, and `src/backend/Taskwright.Api/Taskwright.Api.csproj`, and verify no `.csproj` file contains a `Version` attribute on any `PackageReference`.

## 3. Solution Verification

- [x] 3.1 Run `dotnet restore Taskwright.sln` and `dotnet build Taskwright.sln --no-incremental` and verify the build succeeds with 0 warnings and 0 errors (and verify a deliberate compiler warning or inline `Version` attribute is rejected by `TreatWarningsAsErrors` / CPM, reverting any temporary check).

## Workflow follow-up

- Review `proposal.md`, `design.md`, and `tasks.md`, then run `/opsx:apply` to implement the tasks.
- After merging the PR (`Closes #122`), run `/opsx:archive` to archive the change.
