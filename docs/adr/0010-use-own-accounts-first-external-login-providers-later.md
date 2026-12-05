# ADR 0010: Use own accounts first, external login providers later

- Status: Accepted
- Date: 2026-12-05

## Context

Users need to sign in, and the project needs a first version that works without depending on third parties.

## Decision

- Own accounts with ASP.NET Core Identity first (registration, login, refresh tokens, password reset).
- External login providers (Entra ID, Google, GitHub) come later. This is improvement I13.
- Rate limiting protects login and register (US-044).

## Consequences

- Self-hosters do not need an external identity provider.
- The project carries more security surface, such as password storage and reset flows.
