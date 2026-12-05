# Security policy

## Supported versions

Taskwright is pre-1.0. Only the latest release and the `main` branch receive security fixes. After 1.0 this table will list the supported release lines.

| Version | Supported |
| --- | --- |
| latest release / `main` | Yes |
| older releases | No |

## Reporting a vulnerability

**Please do not open a public issue for security problems.**

Report privately through GitHub's **Report a vulnerability** button on the repository's *Security* tab (private vulnerability reporting). If that is unavailable, contact the maintainers at **SECURITY_EMAIL_ADDRESS** (replace with a monitored address before publishing).

Include, as far as you can:

- A description of the issue and its impact
- Steps to reproduce, or a proof of concept
- The affected version or commit
- Any suggested fix

## What to expect

This is a volunteer-run project, so these are goals, not guarantees:

- Acknowledgement within 5 working days
- An initial assessment within 10 working days
- Coordinated disclosure: we agree a fix and a publication date with you, and credit you in the advisory unless you prefer otherwise

## Scope

In scope: the API, the web app, the Docker images and the deployment files in this repository.

Out of scope: vulnerabilities in third-party dependencies that are already publicly known and tracked (Dependabot handles these), social engineering, denial-of-service through sheer volume, and the public demo's data (it is reset regularly and holds no real data). Please do not test against the demo with automated scanners.

## Hardening notes for self-hosters

- Generate strong, unique values for every secret in `.env`. Never commit `.env`.
- Put the app behind a reverse proxy with HTTPS and keep the API off the public internet if you can.
- Keep images and the database up to date, and back up PostgreSQL regularly.
- Do not run a publicly reachable instance before authentication and workspace isolation (milestone M2) are in place.

## Project practices

Secrets are never stored in the repository; CI uses workload identity federation instead of long-lived cloud keys; CodeQL and Dependabot run on every change; login and registration endpoints are rate limited.
