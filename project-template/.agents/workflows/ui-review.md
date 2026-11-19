---
description: Run one of the 100 UI/UX prompt commands (audit, accessibility, wireframe, design system, etc.) on a screen or requirement
---

# UI/UX Review and Design Commands

The full library is in `docs/reference/ui-ux-100-slash-prompts.txt` (Aarasoft Academy). Each command has a "Detailed prompt".

1. Ask me which command I want (for example `/audit`, `/accessibility`, `/visualaudit`, `/wireframe`, `/designsystem`, `/handoff`, `/seniorreview`) and what the input is (a screenshot I attach, a file path, a URL, or a requirement). If I describe a goal instead, suggest the 2-3 closest commands from the library and let me pick.
2. Search the reference file for that command and read only its entry. Use its "Detailed prompt" as the task instructions, applied to my input.
3. For a website project, also respect `seo-rules/ACCESSIBILITY.md` and `docs/DESIGN.md` if they exist.
4. For review commands (audit, critique, accessibility, contrast), do not change code. Return prioritized findings with severity and exact fixes. For build commands, ask before writing files.
