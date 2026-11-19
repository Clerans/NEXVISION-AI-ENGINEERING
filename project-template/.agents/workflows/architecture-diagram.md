---
description: Draw architecture, workflow, sequence, data-flow or lifecycle diagrams with the Archify skill
---

# Architecture Diagram (Archify)

Uses the `archify` skill. If it is not available in this session, say so and stop.

1. Ask what to draw if I have not said: Architecture, Workflow, Sequence, Data Flow, Lifecycle, or an Architecture Delta (before/after for a design or PR review).
2. If it should reflect this repository, read the repo first and ground the diagram in real files. Do not invent components.
3. Use Archify to generate, validate and deliver a standalone HTML artifact. For repository architecture use: 8-12 core components, one primary path, external dependencies and trust boundaries, with supporting detail in cards instead of extra edges.
4. Save the output under `docs/diagrams/` and tell me the path. Then offer refinements (add a component, move auth left, highlight a path, switch theme).
