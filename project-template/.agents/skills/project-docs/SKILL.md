---
name: project-docs
description: Creates and maintains the standardized 15-document engineering specification suite (PRD, TRD, Architecture, App Flow, Schema, Plan, Security, Testing, Decisions, etc.) before writing application code.
---

# Project Documentation Skill

## 1. Description & Scope
Orchestrates an interactive, structured documentation process that creates the 15 foundational engineering documents required by Antigravity standards. Prevents agent hallucination by capturing all core requirements, constraints, and architecture upfront.

## 2. Trigger Conditions
- Triggered when starting project requirements gathering.
- Triggered on commands: "start project docs", "create PRD", "generate technical specs", `/start-project-docs`.

## 3. Required Inputs
- Core project idea in 1–2 paragraphs.
- Target user definition and primary problem to solve.
- Technical stack preferences (or accept Next.js/TypeScript/PostgreSQL default).

## 4. Tool Requirements
- Interactive Q&A tools or user dialogue.
- Filesystem write tools (`write_file`, `read_file`).

## 5. Execution Instructions
1. Conduct focused, small-group interview to extract: problem, target persona, must-have features, out-of-scope boundaries, and success metrics.
2. Instantiate `docs/PRD.md` using the standardized template in `docs/templates/PRD.md`.
3. Instantiate `docs/TRD.md` detailing frontend, backend, database, auth, and hosting stacks.
4. Instantiate `docs/APP_FLOW.md` detailing all screen routes, navigation, and UX states.
5. Instantiate `docs/UI_UX_DESIGN.md` establishing color tokens, typography, and contrast standards.
6. Instantiate `docs/BACKEND_SCHEMA.md` specifying tables, relationships, and RLS policies.
7. Instantiate `docs/IMPLEMENTATION_PLAN.md` breaking build into vertical slices.
8. Instantiate supporting operational docs: `TASKS.md`, `docs/SECURITY.md`, `docs/TEST_PLAN.md`, `docs/DEPLOYMENT.md`, `docs/DECISIONS.md`, `docs/MEMORY.md`, `docs/CHANGELOG.md`, `docs/API_SPECIFICATION.md`, and `.env.example`.
9. For websites, verify `seo-rules/` exists and append technical SEO tasks to `TASKS.md`.
10. Present a consolidated report listing all generated documents and open `[TODO]` placeholders.

## 6. Expected Outputs
- All 15 engineering documents created under `docs/` and root `TASKS.md`.
- Zero invented business facts; all unverified items marked `[TODO]`.

## 7. Error Handling
- If user provides vague requirements, ask clarifying questions instead of guessing.
- If existing documentation exists, perform additive updates and prompt before overwriting.

## 8. Safety Boundaries
- Never invent client names, phone numbers, addresses, prices, or credentials.
- Do not begin writing application code until user explicitly signs off on PRD and TRD.

## 9. Verification Criteria
- All 15 documents exist on disk and parse valid Markdown.
- Every open variable is formatted as `[TODO: Description]`.

