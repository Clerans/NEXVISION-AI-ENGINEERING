---
name: project-init
description: Bootstraps and initializes a new software project with verified repository configuration, linter/type-check setup, git boundary protection, and database connection scaffolding.
---

# Project Initialization Skill

## 1. Description & Scope
Initializes a new software project following Google Antigravity V2.1 Master Engineering standards. Establishes folder structure, strict type checking, environment templates, git boundaries, and baseline database connectivity without inventing business facts.

## 2. Trigger Conditions
- Triggered when starting a new project from scratch.
- Triggered on commands: "init project", "bootstrap project", "setup new project repository".

## 3. Required Inputs
- Target project path (`ProjectPath`).
- Chosen technology stack (Frontend framework, Backend runtime, Database engine).
- Basic application name and purpose.

## 4. Tool Requirements
- Filesystem write tools (`write_file`, `edit_file`).
- Terminal execution tools (`run_command`) for running `npm init`, `git init`, package installations.

## 5. Execution Instructions
1. Verify target directory exists and is a safe path (not a drive root, system folder, or escaping junction).
2. Initialize version control (`git init` if not already initialized).
3. Ensure `.gitignore` contains `.env*`, `.agents/.backups/`, `node_modules/`, `dist/`, and OS temp files.
4. Scaffold directory structure (`docs/`, `src/`, `tests/`).
5. Copy template files from `docs/templates/` (`PRD.md`, `TRD.md`, `TASKS.md`, `MEMORY.md`, etc.).
6. Create `.env.example` with variable names only. Never commit real keys.
7. Run initial build / type check to guarantee clean baseline.

## 6. Expected Outputs
- Functional project repository with verified `.gitignore` and `.env.example`.
- Initialized documentation suite in `docs/`.
- Summary report of initialized components and next recommended action.

## 7. Error Handling
- If directory creation fails due to permissions, halt and report actionable permission error.
- If dependency installation fails, isolate the failed package, log stderr, and do not mark setup complete.

## 8. Safety Boundaries
- Never overwrite existing files without explicit user confirmation.
- Never write credentials to files.
- Reject drive roots (`C:\`) and Windows system folders.

## 9. Verification Criteria
- `git status` runs cleanly.
- `npm run build` or language equivalent executes with exit code 0.
- All template files contain explicit `[TODO]` placeholders for unestablished facts.

