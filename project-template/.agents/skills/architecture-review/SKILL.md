---
name: architecture-review
description: Generates, validates, and audits interactive system architecture, sequence, data-flow, and lifecycle diagrams using Archify and Mermaid, enforcing strict component boundaries and resilience patterns.
---

# Architecture Review Skill

## 1. Description & Scope
Audits the architectural design of software systems against Antigravity Architecture Standards. Generates interactive visual architecture artifacts (standalone HTML diagrams via Archify or embedded Mermaid diagrams) to visualize component boundaries, trust perimeters, data flow pipelines, and failure modes.

## 2. Trigger Conditions
- Triggered when reviewing system architecture, adding major modules, or refactoring services.
- Triggered on commands: "architecture diagram", "review architecture", "generate system diagram", `/architecture-diagram`.

## 3. Required Inputs
- Target codebase or architectural specification (`docs/ARCHITECTURE.md`, `docs/TRD.md`).
- Target diagram type (System Overview, Component Sequence, Data Lineage, State Lifecycle, or Architecture Delta).

## 4. Tool Requirements
- Codebase inspection tools (`read_file`, `search_code`).
- Archify CLI (`node bin/archify.mjs` or `npx skills run archify`) or Mermaid generator.

## 5. Execution Instructions
1. Inspect `docs/ARCHITECTURE.md` and codebase to identify system boundaries, external APIs, and persistence stores.
2. Verify adherence to stateless web tier, connection pooling, and multi-tier caching standards.
3. Generate typed JSON Intermediate Representation (IR) for Archify or Mermaid diagram source.
4. Validate diagram schema against layout and boundary rules.
5. Deliver standalone HTML artifact or embed validated Mermaid diagram into documentation.
6. Provide an architecture risk evaluation detailing single points of failure and bottleneck risks.

## 6. Expected Outputs
- Validated architecture diagram (standalone HTML or embedded Mermaid in `docs/ARCHITECTURE.md`).
- Architecture assessment report detailing boundary enforcement and resilience recommendations.

## 7. Error Handling
- If codebase is missing documentation, inspect package definitions and entrypoints to infer structure before confirming with user.
- If Archify validator fails, repair node relationships and re-validate before delivery.

## 8. Safety Boundaries
- Never commit private IP addresses, production credentials, or internal topology secrets in diagrams.
- Do not modify application source code during architectural review.

## 9. Verification Criteria
- Diagram renders without syntax or layout errors.
- Trust boundaries and data flows match actual implementation.

