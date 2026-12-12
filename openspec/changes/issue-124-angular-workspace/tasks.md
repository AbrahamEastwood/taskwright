# Tasks

## 1. Scaffold Angular Workspace (Frontend)

- [x] 1.1 Create the `src/frontend/taskwright-web` workspace using `@angular/cli` v22 with `--standalone`, `--routing`, `--style=css`, `--strict`, `--skip-git`, `--package-manager=npm`, and `--test-runner=karma`, and verify `package.json`, `angular.json`, and `package-lock.json` exist in `src/frontend/taskwright-web`
- [x] 1.2 Verify `tsconfig.json`, `tsconfig.app.json`, and `tsconfig.spec.json` enable TypeScript strict mode (`strict: true`, `noImplicitOverride: true`, `noPropertyAccessFromIndexSignature: true`, `noImplicitReturns: true`, `noFallthroughCasesInSwitch: true`) and Angular strict compiler options (`strictInjectionParameters: true`, `strictInputAccessModifiers: true`, `strictTemplates: true`), and confirm `npx tsc --noEmit -p tsconfig.app.json` passes

## 2. Configure ESLint and Prettier

- [x] 2.1 Add `angular-eslint` (`npx ng add angular-eslint --skip-confirmation`) and verify `eslint.config.js` configures TypeScript, Angular (`@angular-eslint/prefer-standalone`), and Angular template rules including template accessibility rules
- [x] 2.2 Install `prettier` and `eslint-config-prettier`, add `.prettierrc` (consistent with Angular HTML/TS formatting, including `angular` parser override for `*.html`) and `.prettierignore`, integrate `eslint-config-prettier` into `eslint.config.js`, and update `package.json` `"lint"` to run `ng lint && prettier --check .` (plus `"format": "prettier --write ."`) — verify `npm run lint` passes with exit code 0

## 3. Minimal Hello Page Component and Unit Tests

- [x] 3.1 Update the standalone root component (`src/app/app.ts`, `src/app/app.html`, `src/app/app.css`) to render a clean Taskwright hello page using `signal()` and Angular's new control flow (`@if` / `@for`), ensuring accessible headings/landmarks and no lint or formatting violations (`npm run lint` passes)
- [x] 3.2 Update/add component unit tests in `src/app/app.spec.ts` covering root component creation, rendered heading/content, and signal/control-flow behavior, and verify `npm test -- --watch=false --browsers=ChromeHeadless` passes

## 4. End-to-End Workspace Verification

- [x] 4.1 Run `npm ci`, `npm run lint`, `npm test -- --watch=false --browsers=ChromeHeadless`, and `npx ng build --configuration production --base-href /taskwright/` from `src/frontend/taskwright-web` and verify `dist/taskwright-web/browser/index.html` is produced with zero errors or warnings (matching `.github/workflows/deploy-pages.yml`)
- [x] 4.2 Verify `git status` shows no unintended files outside `src/frontend/taskwright-web` (such as `node_modules/` or `dist/` tracked by git)

## Workflow follow-up

- Review and approve this change (`openspec/changes/issue-124-angular-workspace/`) before running `/opsx:apply`.
- Implement on a `feat/angular-workspace` branch and open a PR referencing `Closes #124`.
- Archive the OpenSpec change (`/opsx:archive`) once merged.
