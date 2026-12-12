# Proposal

## Why

Taskwright needs its Angular frontend workspace in `src/frontend/taskwright-web` so subsequent M0 workflows (`.github/workflows/deploy-pages.yml`, CI frontend checks in #128, OpenAPI client generation in #134) and M1 UI stories have a strict, linted, and tested foundation from day one.

- **GitHub Issue:** [#124 — Create the Angular workspace with strict mode and ESLint](https://github.com/AbrahamEastwood/taskwright/issues/124) (historically tracked as `US-005`)
- **Milestone:** `M0 Foundation`

## What Changes

- Scaffold a new Angular application workspace at `src/frontend/taskwright-web` using standalone components, signals, new control flow (`@if`, `@for`), routing, and CSS styling.
- Enable TypeScript strict mode (`strict: true` and strict compiler flags) and Angular strict template type-checking (`strictTemplates: true`, `strictInjectionParameters: true`, `strictInputAccessModifiers: true`).
- Configure `angular-eslint` and Prettier (`prettier` + `eslint-config-prettier` / formatting check) so `npm run lint` validates both linting and formatting rules and passes cleanly.
- Configure Karma + Jasmine (`--test-runner=karma`) for unit tests so `npm test -- --watch=false --browsers=ChromeHeadless` works with the existing `.github/workflows/deploy-pages.yml` and upcoming #128 CI workflow.
- Produce a minimal starter/hello page and component unit test; PrimeNG, `TaskwrightPreset` dark-first theme, `core/`/`shared/`/`features/` scaffolding, and `eslint-plugin-boundaries` remain out of scope for this change.

### Acceptance Criteria (from #124)

- [ ] The app lives in `src/frontend/taskwright-web` and uses standalone components, signals and the new control flow
- [ ] TypeScript strict mode and Angular strict templates are on
- [ ] `"npm run lint"` runs angular-eslint and Prettier and passes

_No changes proposed to the acceptance criteria._

### Applicable ADRs

- **ADR 0011** (*Use Angular standalone components with signals and services*): Applies directly — standalone components, signals, new control flow, strict mode, and ESLint from the start (`US-005`). Note that `eslint-plugin-boundaries` for `data-access`/`feature`/`ui`/`util` is explicitly deferred per #124 technical notes until feature folders are introduced.
- **ADR 0015** (*Host the live demo on GitHub Pages, Cloud Run and Neon*): Applies indirectly — `.github/workflows/deploy-pages.yml` expects `src/frontend/taskwright-web`, `npm test -- --watch=false --browsers=ChromeHeadless`, and production build output in `dist/taskwright-web/browser`.
- **ADR 0012** (*PrimeNG / Angular CDK*) and **ADR 0016** (*Dark-first design language*): Deferred; not installed or wired in this minimal M0 workspace story.
- **New ADR needed?** No. This change implements existing architectural decisions without introducing a new framework or changing module boundaries.

## Capabilities

### New Capabilities

_None — this is M0 tooling and workspace scaffolding (`skip_specs: true` in `.openspec.yaml`). Architecture, tooling, and infrastructure choices belong in ADRs rather than behavioural specs._

### Modified Capabilities

_None._

## Impact

- **New directory:** `src/frontend/taskwright-web/` (`angular.json`, `package.json`, `package-lock.json`, `tsconfig*.json`, `eslint.config.js`, `.prettierrc*`, `karma.conf.js` if needed, and `src/app/`).
- **Existing CI/Automation:** Unblocks `.github/workflows/deploy-pages.yml`, `.github/dependabot.yml` (`npm` ecosystem at `/src/frontend/taskwright-web`), and downstream issues #128, #129, #134, and #150.
- **Backend / API:** No changes to `src/backend/` or OpenAPI contracts.
