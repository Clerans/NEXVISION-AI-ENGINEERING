# Antigravity Command & Prompt Index

> **Architecture Note:** This document establishes an unambiguous distinction between **Native Application Commands**, **Agent Skills**, **Agent Workflows**, and the **100-Prompt UI/UX Library**.  
> In Google Antigravity and modern AI IDEs, prompt templates do not automatically register as native IDE slash commands. This index maps each capability to its genuine execution model.

---

## 1. Classification Overview

```
                                ┌──────────────────────────────────────────────┐
                                │          ANTIGRAVITY CAPABILITY TAXONOMY    │
                                └──────────────────────────────────────────────┘
                                                        │
          ┌─────────────────────┬───────────────────────┼───────────────────────┐
          ▼                     ▼                       ▼                       ▼
  [Native Commands]      [Agent Skills]         [Agent Workflows]      [Prompt Templates]
  Host IDE runtime       Folder with SKILL.md   Markdown instructions  100-Prompt reference
  e.g. /goal, /plan      e.g. security-audit    e.g. pre-launch-audit  e.g. /ui, /uidesign
  Hardcoded in client    Modular, portable      Workspace instructions Copy-pasted or prompt
```

---

## 2. Category 1: Native Application Slash Commands

These are native application slash commands recognized by the Antigravity runtime and chat UI:

| Command | Native Execution Behavior | When to Use |
|---|---|---|
| `/goal` | Autonomous persistent execution mode for long-running engineering tasks. | Large feature implementations or overnight tasks. |
| `/plan` | Activates deep step-by-step reasoning and plan generation before execution. | High-complexity refactors or multi-module changes. |
| `/compact` | Summarizes and compacts active conversation context to free token window. | Long-running sessions approaching context boundary. |
| `/browser` | Triggers dedicated browser subagent for interactive live web workflows. | Interactive client-rendered web apps and form automation. |
| `/grill-me` | Interactive requirement extraction interview to resolve design decisions. | Ambiguous user requests before coding. |
| `/teamwork` | Autonomous multi-agent coordination swarm across subagents. | Parallel independent workstreams. |
| `/learn` | Persists learned setup fixes and behavioral customizations to memory. | After correcting an agent or fixing complex configuration. |
| `/schedule` | Sets recurring cron jobs or one-time timers for automated execution. | Background monitoring or scheduled tasks. |

---

## 3. Category 2: Local & Global Agent Skills

Packaged under `.agents/skills/<skill-name>/SKILL.md` (project scope) or `~/.gemini/config/skills/` (global scope). Activated automatically by Antigravity based on task intent and YAML frontmatter description:

| Skill Name | Scope | Capability & Purpose |
|---|---|---|
| `project-init` | Project | Bootstraps project dependencies, database connections, and git boundaries. |
| `project-docs` | Project | Creates the 15 foundational engineering documents in `docs/`. |
| `architecture-review` | Project | Audits system boundaries, data flows, and component coupling using Archify. |
| `ui-review` | Project | Audits UI against design briefs, responsive viewports, and UX states. |
| `security-audit` | Project / Global | 6-phase source security audit following Cloudflare methodology. |
| `playwright-testing` | Project / Global | Headless browser automation, assertions, and DOM snapshots via Playwright MCP. |
| `seo-audit` | Project | Technical SEO audit against `seo-rules/` and Google search guidelines. |
| `performance-audit` | Project | Core Web Vitals audit (LCP, INP, CLS) and bundle optimization. |
| `accessibility-audit` | Project | WCAG 2.2 AA accessibility verification across contrast, keyboard, and ARIA. |
| `release-readiness` | Project | Audits against the master 42-page checklist and pre-launch quality gates. |
| `mcp-diagnostics` | Project / Global | Validates MCP server connectivity, JSON-RPC handshakes, and tool schemas. |
| `powershell-setup-verify`| Project | Validates Windows PowerShell environment and script integrity. |

---

## 4. Category 3: Legacy Agent Workflows

Located in `.agents/workflows/*.md`. Triggered via workspace slash references:

1. `/start-project-docs` — Sequential interview creating initial documentation.
2. `/pre-launch-audit` — Pre-launch checklist review.
3. `/architecture-diagram` — Archify visual architecture generation.
4. `/ui-review` — Design brief alignment check.
5. `/security-audit` — Source-only security scan.
6. `/test-with-playwright` — Browser-based regression testing.
7. `/post-launch-seo` — Search Console and sitemap submission playbook.

---

## 5. Category 4: The 100 UI/UX Prompt Templates

The 100 prompts in `ui-ux-100-slash-prompts.txt` are **reusable prompt templates** for designers and developers. They serve as structured prompt inputs to paste into AI chat or prompts, categorized across 10 functional domains:

1. **UI Design (Prompts 01–15):** `/ui`, `/uidesign`, `/modernui`, `/minimalui`, `/cleanui`, `/dashboardui`, `/mobileui`, `/webui`, `/darkmode`, `/lightmode`, `/glassmorphism`, `/neumorphism`, `/bento`, `/microinteractions`, `/wireframe`.
2. **UX Research & Strategy (Prompts 16–25):** `/userflow`, `/userjourney`, `/persona`, `/empathymap`, `/informationarchitecture`, `/usabilitytest`, `/heuristicevaluation`, `/competitoranalysis`, `/problemstatement`, `/valueproposition`.
3. **Design Systems & Components (Prompts 26–40):** `/designsystem`, `/colorscheme`, `/typography`, `/componentlibrary`, `/buttontypes`, `/formdesign`, `/navigationui`, `/carddesign`, `/tableui`, `/modaldesign`, `/dropdownui`, `/badgedesign`, `/iconography`, `/layoutgrid`, `/designpatterns`.
4. **UX States & Edge Cases (Prompts 41–55):** `/emptystate`, `/loadingstate`, `/errorstate`, `/successstate`, `/onboarding`, `/tooltip`, `/notifications`, `/progressbar`, `/searchui`, `/filterui`, `/pagination`, `/draganddrop`, `/skeletonloader`, `/sessionexpired`, `/maintenancepage`.
5. **Accessibility & Compliance (Prompts 56–65):** `/wcag`, `/contrastchecker`, `/screenreader`, `/keyboardnav`, `/alttext`, `/focusstates`, `/accessibleforms`, `/darkcontrast`, `/touchtargets`, `/ariaattributes`.
6. **Interaction & Micro-animations (Prompts 66–75):** `/hovereffect`, `/clickanimation`, `/pageinteraction`, `/scrollanimation`, `/modaltransition`, `/microinteraction`, `/buttonanimation`, `/cardhover`, `/skeletonshimmer`, `/loadinganimation`.
7. **Copywriting for UI / UX Writing (Prompts 76–85):** `/uxwriting`, `/ctacopy`, `/errormessages`, `/onboardingcopy`, `/emptycopy`, `/tooltipcopy`, `/placeholdertext`, `/pricingcopy`, `/alertmessages`, `/successcopy`.
8. **E-Commerce & Conversion (Prompts 86–92):** `/checkoutui`, `/productcard`, `/pricingtable`, `/cartui`, `/reviewsection`, `/wishlist`, `/faqsection`.
9. **SaaS & Enterprise Dashboards (Prompts 93–97):** `/analyticspage`, `/userpermissionui`, `/activitylog`, `/billingpage`, `/integrationspage`.
10. **Handoff & Audit (Prompts 98–100):** `/designcritique`, `/redesignbrief`, `/developerhandoff`.

