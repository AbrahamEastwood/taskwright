# Contributing to Taskwright

Thanks for your interest! Taskwright is an open source project (MIT) and contributions of every size are welcome: bug reports, documentation, tests, features.

By taking part you agree to follow the [Code of Conduct](CODE_OF_CONDUCT.md).

## Ways to contribute

- **Report a bug or suggest a feature** by opening an issue (search first).
- **Pick up an issue.** Look for `good first issue` and `help wanted`. Comment that you are working on it so nobody duplicates the effort.
- **Improve the docs.** Typos, unclear steps and missing explanations are all fair game.
- **Report a security problem** privately, following [SECURITY.md](SECURITY.md). Never in a public issue.

## Before you start

1. Read [docs/architecture/architecture.md](docs/architecture/architecture.md). It is short and explains the layers, the slice layout and the rules the build enforces.
2. Skim the [ADRs](docs/adr/) so you know which decisions are already made.
3. For anything bigger than a small fix, open or comment on an issue first so we can agree on the approach.

Every issue belongs to a milestone (see the [roadmap](docs/roadmap.md)). Pull requests should link the issue they close.

## Development setup

Requirements: the .NET SDK used by the repo, Node.js 22, Docker.

```bash
# everything (PostgreSQL, migrations, API, web, dashboard)
dotnet run --project src/backend/Taskwright.AppHost

# backend tests (integration tests start a real PostgreSQL with Testcontainers)
dotnet test

# frontend
cd src/frontend/taskwright-web
npm ci
npm run lint
npm test -- --watch=false
```

## Workflow

- **Trunk-based development.** Branch from `main`, keep branches short-lived and pull requests small and focused.
- **Branch names:** `feat/create-task`, `fix/rename-conflict`, `docs/readme-typos`.
- **Conventional Commits:** `feat(planning): create task`, `fix(web): keep draft on conflict`, `docs: explain outbox`. Scopes follow the bounded contexts and layers (`planning`, `identity`, `web`, `infra`, ...). Breaking changes use `!` or a `BREAKING CHANGE:` footer.
- **Pull requests** use the template. Required CI checks must pass and at least one maintainer review is needed before merge.

## Coding guidelines

The short version; the architecture document has the detail.

**Backend**

- Put code in the feature slice it belongs to. Do not create technical folders such as `Services` or `Helpers`.
- Respect the dependency rule. Domain references nothing; contexts do not reference each other's entities or tables.
- Protect invariants in aggregates and value objects, not in handlers or endpoints.
- Return `Result<T>` for expected failures; exceptions are for the unexpected.
- Queries may project straight from EF Core; commands go through aggregates.
- No mediator library: use the hand-rolled handlers and decorators.
- Style is enforced by `.editorconfig` and analyzers; the build treats warnings as errors.

**Frontend**

- Standalone components, signals, the new control flow, functional guards and interceptors.
- Respect the feature structure `data-access` / `feature` / `ui` / `util`. `ui` components are dumb (inputs and outputs only). Features do not import other features.
- Use the generated API client; never hand-write calls for endpoints that are in the OpenAPI document.
- Accessibility is a requirement, not a polish step: labels, keyboard operation, focus management, contrast (WCAG 2.2 AA).

## Tests

Write the tests that match the change:

| Change | Tests |
| --- | --- |
| Domain behaviour | Domain unit tests |
| Handler logic | Handler tests |
| Endpoint or persistence | API integration tests (Testcontainers, real PostgreSQL) |
| UI behaviour | Angular component tests |
| Critical user flow | Playwright end-to-end test |

Architecture tests must stay green. If one fails, fix the code, not the test, unless the rule itself should change, which needs an ADR.

## Do I need an ADR?

Yes, when the change introduces a new framework or library, a new pattern, changes a layer or context boundary, adds infrastructure, or is hard to reverse. Copy the template in `docs/adr/`, number it, and add it to the index. When in doubt, ask in the issue.

## Definition of done

A change is done when:

- [ ] It builds with no warnings and all tests pass locally and in CI
- [ ] Tests for the new behaviour exist, including failure cases
- [ ] Architecture tests are green
- [ ] The OpenAPI document and generated client are up to date (if the API changed)
- [ ] Accessibility is considered for UI changes
- [ ] Docs and, where needed, an ADR are updated
- [ ] No secrets or personal data are committed
- [ ] The pull request links its issue and the issue has a milestone

## Using AI coding assistants

AI agents are welcome. You are responsible for what you submit: read, run and understand the generated code before you open a pull request. Agents must follow [AGENTS.md](AGENTS.md). Pull requests that look like unreviewed bulk output may be closed.

## Licensing

By contributing you agree that your contribution is licensed under the project's [MIT license](LICENSE).
