# UI/UX Design System Brief

> **Document Status:** SKELETON / READY FOR VISUAL SPECIFICATION  
> **Last Updated:** [TODO: Date]  
> **Project Name:** [TODO: Project Name]  

---

## 1. Visual Direction & Aesthetic Principles

* **Design Tone:** [TODO: e.g. Minimalist, Enterprise Clean, Developer-First, Modern SaaS]
* **Design Density:** [TODO: e.g. High density for dashboards, spacious for landing pages]
* **Motion & Transitions:** Subtle, purposeful transitions (150ms–250ms ease-out). Respect `prefers-reduced-motion`.

---

## 2. Color Palette & Theming (Light & Dark)

| Role | Token Name | Light Mode Value | Dark Mode Value | Usage / Notes |
|---|---|---|---|---|
| Primary Brand | `color-primary` | [TODO: e.g. #2563EB] | [TODO: e.g. #3B82F6] | Primary CTA buttons, active links |
| Background Canvas | `color-bg-canvas` | [TODO: e.g. #FFFFFF] | [TODO: e.g. #09090B] | Default application background |
| Surface / Cards | `color-bg-surface` | [TODO: e.g. #F4F4F5] | [TODO: e.g. #18181B] | Card background, modal dialogs |
| Foreground Text | `color-text-main` | [TODO: e.g. #09090B] | [TODO: e.g. #F4F4F5] | Primary headings, body copy |
| Muted Text | `color-text-muted` | [TODO: e.g. #71717A] | [TODO: e.g. #A1A1AA] | Captions, secondary labels |
| Destructive / Error | `color-destructive` | [TODO: e.g. #DC2626] | [TODO: e.g. #EF4444] | Danger buttons, validation errors |

---

## 3. Typography Hierarchy

* **Heading Font:** [TODO: Font Family, e.g. Inter, Geist Sans, Plus Jakarta Sans]
* **Body Font:** [TODO: Font Family, e.g. Inter, System UI]
* **Monospace Font:** [TODO: e.g. JetBrains Mono, Fira Code]

| Scale Token | Font Size | Line Height | Weight | Usage |
|---|---|---|---|---|
| `text-display` | 36px–48px | 1.15 | Bold (700) | Landing page hero titles |
| `text-h1` | 30px–36px | 1.2 | Semi-Bold (600) | Page titles (one per page) |
| `text-h2` | 24px–28px | 1.3 | Semi-Bold (600) | Section headings |
| `text-body` | 15px–16px | 1.5 | Normal (400) | Standard paragraphs |
| `text-caption`| 12px–13px | 1.4 | Normal (400) | Helper text, badges |

---

## 4. Component Standards & Accessibility (WCAG 2.2 AA)

* **Minimum Contrast Ratio:** 4.5:1 for body copy against background; 3:1 for large text and UI components.
* **Focus Indicators:** Uncompromised, high-visibility focus ring (`ring-2 ring-primary ring-offset-2`).
* **Touch Targets:** Minimum 44×44px interactive tap area on mobile viewports.
* **Semantic Elements:** Standard `<button>`, `<input>`, `<select>`, `<dialog>`, and `<main>` elements over generic `<div>` wrappers.

