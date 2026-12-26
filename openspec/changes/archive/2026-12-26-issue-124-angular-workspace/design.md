# Design

## Context

See [proposal.md](proposal.md) for motivation and issue alignment. Currently, `src/frontend/` does not exist on `master`, while `.github/workflows/deploy-pages.yml`, `.github/dependabot.yml`, `AGENTS.md`, and `CONTRIBUTING.md` already expect the Angular workspace at `src/frontend/taskwright-web`.

Key existing constraints:
- `.github/workflows/deploy-pages.yml` uses `node-version: 22` and runs:
  - `npm ci`
  - `npm test -- --watch=false --browsers=ChromeHeadless`
  - `npx ng build --configuration production --base-href /taskwright/`
  - `cp dist/taskwright-web/browser/index.html dist/taskwright-web/browser/404.html`
- `AGENTS.md` and `CONTRIBUTING.md` require `npm run lint` and `npm test -- --watch=false` to pass in `src/frontend/taskwright-web`.
- **ADR 0011** mandates standalone components, signals, new control flow (`@if`, `@for`), functional guards/interceptors, strict mode, and ESLint from the start.

## Goals / Non-Goals

**Goals:**
- Generate a clean, up-to-date Angular workspace (`@angular/cli` v22.x, compatible with Node `^22.22.3`) in `src/frontend/taskwright-web` with standalone components, signals, and new control flow demonstrated in the root component.
- Enforce TypeScript strict mode (`strict: true` and strict flags) and Angular strict template checking (`strictTemplates: true`, `strictInjectionParameters: true`, `strictInputAccessModifiers: true`).
- Configure `angular-eslint` (flat config `eslint.config.js`) and Prettier so `npm run lint` runs both ESLint and Prettier verification and passes with zero errors or warnings.
- Configure Karma + Jasmine (`--test-runner=karma`) so `npm test -- --watch=false --browsers=ChromeHeadless` works cleanly with `.github/workflows/deploy-pages.yml` and issue #128.
- Ensure `npx ng build --configuration production --base-href /taskwright/` outputs to `dist/taskwright-web/browser/` as expected by `.github/workflows/deploy-pages.yml`.

**Non-Goals:**
- Installing or configuring PrimeNG, Angular CDK, `TaskwrightPreset`, or `theme.css` (ADR 0012 / ADR 0016 — deferred to shell/UI stories).
- Creating `core/`, `shared/`, or `features/*` slice directories or configuring `eslint-plugin-boundaries` (deferred per #124 technical notes).
- Configuring OpenAPI client generation (#134) or CI PR workflows (#128).
- Creating a `Dockerfile` for `src/frontend/taskwright-web` (belongs to #126 / Docker Compose).

## Decisions

### 1. Angular CLI v22 Workspace Configuration
- **Decision:** Generate the workspace via Angular CLI (`@angular/cli@22`) inside `src/frontend/taskwright-web` with `--standalone`, `--routing`, `--style=css`, `--strict`, `--skip-git`, `--package-manager=npm`, and `--test-runner=karma`.
- **Rationale:**
  - `@angular/cli@22.3.1` explicitly supports Node `^22.22.3`, matching Node 22 in `.github/workflows/deploy-pages.yml`.
  - Plain CSS (`--style=css`) matches `docs/design/theme/taskwright-theme.css` and avoids unnecessary Sass compilation overhead.
  - Angular's default `@angular/build:application` builder outputs browser bundles to `dist/taskwright-web/browser/`, matching `.github/workflows/deploy-pages.yml`.
- **Alternatives considered:**
  - *Using `2016` file naming (`app.component.ts`)* vs *`2025` default (`app.ts`)*: Accept Angular 22's default (`2025` style guide) unless a repo convention requires `.component.ts`; document the chosen naming in ESLint rules if needed.

### 2. Unit Test Runner: Karma vs. Vitest
- **Decision:** Pass `--test-runner=karma` when generating the workspace, keeping Jasmine + Karma with `ChromeHeadless` support.
- **Rationale:** Angular 22 defaults to Vitest (`@angular/build:unit-test`), which does not accept `--browsers=ChromeHeadless` out of the box. `.github/workflows/deploy-pages.yml` is already merged on `master` and executes `npm test -- --watch=false --browsers=ChromeHeadless`, and issue #128 explicitly specifies `ChromeHeadless`. Using `--test-runner=karma` satisfies both without modifying existing workflows or creating a surprise migration.
- **Alternatives considered:**
  - *Default Vitest runner*: Would require modifying `deploy-pages.yml` and issue #128 acceptance criteria (or configuring `@vitest/browser`), which is outside #124 scope. Migrating from Karma to Vitest later can be done cleanly in a dedicated tooling PR if desired.

### 3. ESLint (`angular-eslint`) + Prettier Integration
- **Decision:** Install and configure `angular-eslint` (`ng add angular-eslint`) with ESLint flat config (`eslint.config.js`), add `prettier` and `eslint-config-prettier` (so ESLint formatting rules never conflict with Prettier), and configure `"lint"` in `package.json` to run `ng lint && prettier --check .` (plus a `"format": "prettier --write ."` convenience script).
- **Rationale:**
  - Running `ng lint && prettier --check .` inside `npm run lint` ensures a single command verifies both Angular/TypeScript lint rules (including `@angular-eslint/prefer-standalone` and template accessibility rules) and Prettier formatting, directly satisfying acceptance criterion 3 (`"npm run lint" runs angular-eslint and Prettier and passes`).
  - Using `eslint-config-prettier` with a standalone `prettier --check .` step avoids `eslint-plugin-prettier` performance overhead and keeps ESLint diagnostics focused on code quality and Angular template/a11y rules.
  - A `.prettierignore` file will exclude `dist/`, `.angular/`, `coverage/`, and `node_modules/`.
- **Alternatives considered:**
  - *`eslint-plugin-prettier` inside ESLint*: Slower and mixes formatting diffs into ESLint rule output; `eslint-config-prettier` + `prettier --check .` is cleaner and idiomatic.

### 4. Root Component (`App`) Demonstrating Signals & Control Flow
- **Decision:** Update the generated standalone root component (`App` in `src/app/app.ts` / `app.html`) to render a clean, minimal Taskwright hello page using `signal()` and `@if` / `@for` control flow, backed by unit tests verifying rendering and signal state.
- **Rationale:** Satisfies acceptance criterion 1 ("uses standalone components, signals and the new control flow") and provides a clean hello page for GitHub Pages (#129) while staying minimal.

### 5. ADR Compliance
- Follows **ADR 0011** and **ADR 0015** with no deviations. `eslint-plugin-boundaries` is intentionally deferred until feature folders (`data-access`, `feature`, `ui`, `util`) exist, matching the technical note in #124.

## Risks / Trade-offs

- **Karma deprecation in Angular 22** → Angular 22 marks `--test-runner=karma` as deprecated in favor of Vitest. Mitigation: keep test setup minimal and standard (Jasmine specs) so migrating to Vitest in a future M0/M7 cleanup is straightforward, while keeping `deploy-pages.yml` green today.
- **Node 22 patch version locally/in CI** → `@angular/cli@22.3.1` requires Node `^22.22.3` (or 24/26). `actions/setup-node@v4` with `node-version: 22` resolves the latest 22.x release in CI; contributors on older 22.x patch versions may see an engine warning or need Node >= 22.22.3 (local environment has Node v26.13.1).
- **Local Chrome availability for headless Karma tests** → `ChromeHeadless` requires Chromium/Chrome (or `CHROME_BIN` set to Edge/Chrome on Windows) when running locally; GitHub Actions `ubuntu-latest` includes Chrome preinstalled.
