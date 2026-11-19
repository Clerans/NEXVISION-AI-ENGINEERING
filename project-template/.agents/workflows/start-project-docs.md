---
description: Create the project documents (PRD, TRD, app flow, design, schema, plan) before any code
---

# Start Project Docs

Goal: create the documentation set that every later task relies on. Do not write application code in this workflow.

1. Ask me for the idea in one paragraph, then ask only the questions needed for the PRD: problem, target user, must-have features, nice-to-have, explicit out-of-scope, success metrics. Ask in small groups, not one giant list.
2. Create `docs/PRD.md` (what and why). Never invent business facts; use `[placeholders]` for anything I have not given.
3. Create `docs/TRD.md` (frontend, backend, database, auth, hosting, third-party APIs, key libraries, env variable names, constraints). Default to Next.js App Router + TypeScript + Tailwind unless I say otherwise.
4. Create `docs/APP_FLOW.md`: every page, navigation, auth flow, 2-3 core journeys, empty/error/loading states, redirects.
5. Create `docs/DESIGN.md`: aesthetic, colors, typography, component style, light/dark, accessibility (WCAG 2.2 AA).
6. If the app has data: create `docs/BACKEND_SCHEMA.md` (tables, relationships, indexes, roles, access rules such as RLS, file storage).
7. Create `docs/IMPLEMENTATION_PLAN.md` in phases: setup, database, auth, core features in dependency order, UI polish, testing, deployment, with done-criteria per phase.
8. Create the working files: `TASKS.md` (phased checklist), `docs/DECISIONS.md`, `docs/MEMORY.md` (current state), `docs/TEST_PLAN.md`, `docs/SECURITY.md`, `.env.example` (names only), `.gitignore` entries for `.env*`.
9. For a website, also confirm `seo-rules/` exists and add website-specific tasks (page registry, metadata, sitemap, schema, accessibility checks) to `TASKS.md`.
10. Summarize what was created and list every placeholder I still need to fill. Stop and wait for my approval before starting TASK-001.
