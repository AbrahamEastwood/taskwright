# ADR 0001: Record architecture decisions

- Status: Accepted
- Date: 2026-12-05

## Context

Taskwright is an open source project that will have many contributors over time. Without a written record, the reasons behind choices get lost and are re-argued in every review.

## Decision

- Architecture decisions are recorded as ADRs in `docs/adr`, one Markdown file per decision, numbered in order (`NNNN-short-title.md`).
- Each ADR has a status, a date, context, decision, consequences and, where useful, alternatives considered.
- `template.md` is the starting point and `README.md` is the index.
- The pull request template asks whether a change needs a new or updated ADR (US-119).
- An accepted ADR is not rewritten. A changed decision gets a new ADR that supersedes the old one.

## Consequences

- New decisions are cheap to record and easy to find, which helps contributors and the maintainer's own memory.
- It takes discipline: the PR template question is the safeguard.
