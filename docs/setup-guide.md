# Setup guide

How to get Taskwright running and how to work with it using an AI agent and OpenSpec.
This guide is agent-independent: it works with GitHub Copilot, Google Antigravity, Kiro, Claude Code or any other supported tool. You can also contribute with no agent at all.

## 1. Prerequisites

| Tool | Why |
| --- | --- |
| Git and the GitHub CLI (`gh`) | Clone, issues, PRs |
| .NET SDK (current LTS) | Backend |
| Docker | PostgreSQL, Testcontainers, `docker compose` |
| Node.js 22 | Angular frontend |

## 2. Run the project

- **Development:** `dotnet run --project src/backend/Taskwright.AppHost` starts PostgreSQL, the migration runner, the API and the Angular dev server, and opens the Aspire dashboard.
- **OpenAPI document:** in `Development`, the API serves the OpenAPI JSON at `GET /openapi/v1.json`; `dotnet build` also emits it to `artifacts/openapi/openapi.json`.
- **Like a self-hoster:** copy `.env.example` to `.env`, then `docker compose up`.
- **Tests:** see `CONTRIBUTING.md`.

## 3. Install OpenSpec

OpenSpec is the spec layer that every agent shares. Install it once per machine.

```powershell
# Windows (PowerShell)
irm https://raw.githubusercontent.com/Fission-AI/OpenSpec/main/scripts/binary/install.ps1 | iex
```

```bash
# macOS / Linux
curl -fsSL https://raw.githubusercontent.com/Fission-AI/OpenSpec/main/scripts/binary/install.sh | sh
```

Alternatives: `npm install -g @fission-ai/openspec@latest` (Node 20.19+) or `brew install openspec`.

Check it with `openspec --version`. OpenSpec collects anonymous usage stats; opt out with `openspec config set telemetry.enabled false` if you prefer.

## 4. Connect your agent

The `openspec/` folder (specs, changes, `config.yaml`) is already in the repo and is the same for everyone. Only the agent integration differs. Run this in the repo root and pick your tool:

```bash
openspec init
# or non-interactive, for example:
openspec init --tools github-copilot,antigravity,kiro
```

| Agent | Tool ID |
| --- | --- |
| GitHub Copilot | `github-copilot` |
| Google Antigravity | `antigravity` |
| Kiro | `kiro` |
| Claude Code | `claude` |
| Cursor | `cursor` |
| Codex | `codex` |
| Gemini CLI | `gemini` |

More than 30 tools are supported. See the [supported tools list](https://github.com/Fission-AI/OpenSpec/blob/main/docs/supported-tools.md) for the full set and install paths.

`openspec init` prints how to invoke the commands in your tool. The canonical form is `/opsx:propose`; some tools spell it `/opsx-propose` or `$openspec-propose`.

**What to commit**

- Always commit `openspec/`.
- The project commits the integration files of its three primary agents (Copilot, Antigravity, Kiro).
- If you use another agent, run `openspec init` locally and keep your tool's folder out of your PR (add it to your local git exclude file).

After upgrading the CLI, run `openspec update` in the repo to refresh the agent instructions.

## 4b. Agent notes

- **GitHub Copilot:** prompt files work as slash commands in IDE extensions (VS Code, JetBrains, Visual Studio). The Copilot CLI does not read them. For the cloud agent on issues, follow the OpenSpec docs section on the GitHub Copilot cloud coding agent.
- **Kiro:** has its own built-in spec feature. In this repo use OpenSpec only, so there is one source of truth.
- **Other agents:** `AGENTS.md` in the repo root is the shared instruction file. If your tool is not supported by `openspec init`, point it at `AGENTS.md` and `openspec/config.yaml`.
- **Quality tip:** OpenSpec works best with strong reasoning models and a clean context. Start each `apply` in a fresh session.

## 5. The workflow

| Step | Command | Result |
| --- | --- | --- |
| Think (optional) | `/opsx:explore` | Options, no files changed |
| Plan | `/opsx:propose issue-145-task-status` | `openspec/changes/issue-145-task-status/` with proposal, specs, design and tasks |
| Review | you | Read and edit the artifacts. Nothing is coded yet |
| Build | `/opsx:apply` | The agent works through `tasks.md` |
| Close | `/opsx:archive` | Deltas merge into `openspec/specs/`, change moves to the archive |

Check progress with `openspec list`.

## 6. Taskwright conventions

- One GitHub issue (`#nnn`) is one change. Every folder in `openspec/changes/` must start with `issue-XXX-`, where `XXX` is the GitHub issue ID (`issue-XXX-short-name`).
- Never use `us-XXX` or `US-XXX` references anywhere in the repo; always use GitHub issue IDs (`#nnn` / `issue-nnn`).
- Put the issue link and the acceptance criteria in the proposal.
- Specs describe behaviour. Architecture and tooling decisions go in an ADR (`docs/adr/`).
- Not everything needs a change: M0 tooling stories, refactors and typo fixes can go straight to a PR.
- Writing code by hand is fine. If it changes behaviour, update the spec in the same PR. The PR template asks.
- Review the spec and design before the code. That is where most agent mistakes can be caught cheaply.

## 7. Troubleshooting

- **Slash commands missing:** run `openspec init` (or `openspec update`) again and restart your editor.
- **Config not applied:** the file must be `openspec/config.yaml` (not `.yml`) and valid YAML.
- **Agent ignores the rules:** keep `context` and `rules` short; verbose config can make output worse.
