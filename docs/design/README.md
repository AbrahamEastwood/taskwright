# Taskwright design

Visual identity and screen designs. The decisions behind them are in [ADR 0016](../adr/0016-dark-first-design-language.md).

| Folder | Contents |
| --- | --- |
| `brand/` | Logo files: `taskwright-logo-dark.svg`, `taskwright-logo-light.svg`, `taskwright-icon.svg` (also usable as favicon) |
| `theme/` | `taskwright-preset.ts` (PrimeNG preset) and `taskwright-theme.css` (extra tokens and page background) |

## Color palette (dark, default)

| Role | Name | Hex | Use |
| --- | --- | --- | --- |
| Surface | Base | `#0B0D14` | Page background, form fields |
| Surface | Surface | `#12151F` | Sidebar, columns, panels |
| Surface | Raised | `#1A1E2B` | Cards, menus, hover |
| Surface | Border | `#272C3D` | Borders and dividers |
| Text | Primary | `#E8EAF2` | Body text |
| Text | Secondary | `#9AA1B8` | Supporting text |
| Text | Muted | `#646B82` | Placeholders, drag handles |
| Accent | Blue | `#4F8CFF` | Primary buttons, links, focus |
| Accent | Blue light | `#7FB0FF` | Text on blue tint |
| Accent | Purple | `#8B5CF6` | Secondary accent, drag outline |
| Accent | Purple light | `#B79DFB` | Labels, "wright" in the wordmark |
| Status | Success | `#34D399` | Done, Low priority |
| Status | Warning | `#FBBF24` | Medium priority |
| Status | Orange | `#FB923C` | High priority |
| Status | Danger | `#F87171` | Urgent priority, overdue |

**Brand gradient:** `linear-gradient(135deg, #4F8CFF, #8B5CF6)`. Logo and hero moments only.

### Chips (background / text)

| Chip | Background | Text |
| --- | --- | --- |
| Status: To do | `#1A1E2B` | `#9AA1B8` |
| Status: Doing | `#1E2A4A` | `#7FB0FF` |
| Label (default) | `#2A2150` | `#B79DFB` |
| Priority Low `▼` | `#12302A` | `#34D399` |
| Priority Medium `◆` | `#3A2F10` | `#FBBF24` |
| Priority High `▲` | `#3A2314` | `#FB923C` |
| Priority Urgent `▲▲` | `#4A1D22` | `#F87171` |
| Overdue | outline `#F87171` | `#F87171`, with a warning icon and text |

Rules:

- Priority is always shown with color, glyph and text. Color alone never carries meaning.
- Labels are purple by default and can be recolored per project (US-058).
- Avatars are neutral gray (`#272C3D` with `#E8EAF2`), so they are not mistaken for labels.
- A task is done when its status is Done. There is no separate done checkbox on tasks (US-026). Subtasks keep a checkbox.

## Logo

A checkmark built from two joined planks: the short plank is blue, the long plank purple. The wordmark is "Task" (regular) and "wright" (bold, light purple).

- Use the dark logo on dark backgrounds and the light logo (deeper purple `#7C3AED`) on light backgrounds.
- The icon works down to 16 px and doubles as the favicon.
- The wordmark is live text (Inter with system fallbacks). Convert it to outlines before 1.0.

## Theme setup (Angular + PrimeNG)

```ts
// app.config.ts
providePrimeNG({
  theme: {
    preset: TaskwrightPreset,
    options: { darkModeSelector: '.app-dark' },
  },
})
```

Add `class="app-dark"` to `<html>` in `index.html`, and import `theme.css` in the global styles.

## Screens

### App shell

- **Sidebar (desktop):** logo, workspace switcher (US-072), search, Today / Upcoming / My tasks (US-067), project list with open task counts (US-022), collapsed Archived group, user menu at the bottom.
- **Header:** breadcrumb, List/Board toggle (US-054), alerts with an unread counter (US-088), avatar.
- **Phone:** the sidebar becomes a menu button, the board shows one column at a time through tabs (US-093), and a floating + button adds a task.
- M1 ships a slimmer shell: the workspace switcher and alerts arrive in M5 and M6.

### Board

- Toolbar: List/Board toggle, search, filter, **+ Add task**, and a priority legend.
- Columns To do, Doing and Done with a count; a work-in-progress limit shows as "2 / 3" (US-053). Each column has an **+ Add task** link, and a **+ Add column** slot ends the row.
- Card: title, ⋯ menu for a keyboard-accessible move (US-052), purple labels, priority chip, overdue chip, subtask progress, due date, avatar.
- Dragging: the held card gets a purple outline and the drop target a dashed blue outline (US-050).

### List

- First column is the **status dropdown**, then title (with subtask count), priority, labels, due date and a ⋯ menu.
- Removable filter chips, **Save as view** (US-066), sort indicator on the column header (US-065), no due date sorts last.
- Done tasks are in a collapsed group. A footer shows "Showing 5 of 48 · Load more" (US-070).
- The focused row shows a blue focus outline.

### Task detail panel

- Opens as a side panel over the board (full screen on phone).
- Header: **status dropdown** (To do, Doing, Done) next to an editable title, ⋯ menu (duplicate, move, delete) and close. A "Saved" note shows autosave.
- Fields: priority, due date, labels, assignee.
- Description with Write and Preview tabs (US-071), subtasks with progress, drag handles and checkboxes (US-060 to US-062), tabs for Comments and Activity (US-078 to US-081).

## Open points

- **Contrast:** Muted (`#646B82`) is roughly 3.7:1 on the base color, below WCAG AA for small text (US-091). Use Secondary for anything essential, such as "No due date", and verify all pairs with a contrast checker.
- **Conflict state:** a banner in the panel when someone else changed the task (US-032) is not designed yet.
- **Icons:** the wireframes use text placeholders. PrimeIcons is the obvious choice.
- **Typeface:** Inter is assumed. Confirm it and self-host it.
- **Light theme:** designed in M7 (US-092).
- **Linked tasks:** not designed (I16).
