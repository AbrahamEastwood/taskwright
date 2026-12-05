# ADR 0016: Use a dark-first design language with a blue and purple palette

- Status: Accepted
- Date: 2026-12-05

## Context

Taskwright has no visual identity yet. Before the first screens are built, the project needs a shared palette, a logo, a way to apply them to PrimeNG (ADR 0012) and agreed layouts for the main screens, so that contributors do not each invent their own look. The maintainer prefers dark mode and blue and purple accents.

## Decision

- **Dark mode is the default.** The `app-dark` class is set on `<html>`. A light theme follows in M7 (US-092).
- **Palette:** a blue-black base (`#0B0D14`, `#12151F`, `#1A1E2B`, border `#272C3D`), blue `#4F8CFF` as the primary accent and purple `#8B5CF6` as the secondary accent. The full list is in `docs/design/README.md`.
- **PrimeNG:** one custom preset, `TaskwrightPreset`, extends Aura. Tokens PrimeNG has no slot for live in `theme.css`.
- **Brand gradient** (blue to purple) is used for the logo and hero moments only, never on UI controls.
- **Priority** has four levels shown as chips with color, a glyph and text: Low (green, ▼), Medium (yellow, ◆), High (orange, ▲) and Urgent (red, ▲▲). Color is never the only signal.
- **Overdue** is an outlined red chip with an icon and text, so it cannot be confused with Urgent.
- **Labels** use a purple tone by default and can be recolored per project (US-058). Avatars are neutral gray.
- **Status instead of a done checkbox.** A status dropdown (To do, Doing, Done) sits next to the title in the task detail and in the first column of the list. A task is done when its status is Done (US-026). Subtasks keep a checkbox.
- **Logo:** a checkmark built from two joined planks (blue and purple) with a two-tone wordmark ("Task" regular, "wright" bold in light purple).
- **Screens:** wireframes for the board, the list, the task detail panel and the app shell are described in `docs/design/README.md`.

## Consequences

- Every screen can be built from the same tokens, and the PrimeNG components pick the theme up automatically.
- Dark-first means the light theme needs its own contrast check before it ships.
- The muted text color is below WCAG AA contrast for small text, so it is for placeholders and decoration only (see the open points in the design doc).
- Status as the single source of truth for "done" simplifies the domain model, but stories 23, 26, 28, 33, 47, 50 and 61 had to be adjusted.
- Linking tasks to each other is not designed yet (improvement I16).

## Alternatives considered

- **Stock Aura theme:** fastest, but gives the project no identity.
- **Purple for priority:** replaced by the green, yellow, orange and red scale, which is more intuitive.
- **Checkbox next to a status:** two sources of truth for the same fact.
