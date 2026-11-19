# Project Workflow Rules (documentation-first, small steps)

## Before coding

- Read the project docs that exist: `docs/PRD.md`, `docs/TRD.md`, `docs/ARCHITECTURE.md`, `docs/APP_FLOW.md`, `docs/DESIGN.md`, `docs/BACKEND_SCHEMA.md`, `docs/IMPLEMENTATION_PLAN.md`, `docs/SECURITY.md`, `docs/TEST_PLAN.md`, `docs/DECISIONS.md`, `docs/MEMORY.md`, `TASKS.md`. Treat them as the source of truth.
- If a document I would need is missing, say which one and offer to create it (`/start-project-docs`). Do not guess architecture or stack.
- For large changes, state a plan first and wait for my approval.

## The loop for every feature

READ → UNDERSTAND → PLAN → IMPLEMENT → TEST → REVIEW → FIX → COMMIT → UPDATE DOCS

- Work on one task at a time (one `TASKS.md` item). Build complete vertical slices (UI + logic + data) rather than whole layers.
- Do not modify unrelated files. Reuse existing components and logic. No second database layer.
- Do not change a decision in `docs/DECISIONS.md` without asking.
- After each feature: run lint, type check, tests and build (use the project's real scripts) and report results. Never claim something passes without running it.
- Update `TASKS.md` and `docs/MEMORY.md` after finishing a task.

## Debugging

When something breaks: find the root cause first and report it (what fails, why, which file, smallest fix, how to test). Then implement the smallest fix. No unrelated refactors.

## Security basics

- Never put secrets in code or commit `.env` files. Keep `.env.example` with variable names only.
- Validate input on the server. Verify authorization server-side. Check database access rules (e.g. Supabase Row Level Security) instead of assuming tables are protected.
- Ask before destructive actions: deleting files, dropping data, force-pushing, deploying, changing production settings.

## Git

Small commits with descriptive messages. Use feature branches for larger work. Preview deployment before production.
