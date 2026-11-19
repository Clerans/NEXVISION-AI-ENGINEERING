# Project Memory & Agent Context State

> **Document Status:** LIVING PERSISTENT CONTEXT FOR CODING AGENTS  
> **Rule:** Update this document at the conclusion of every work session or major task.  

---

## 1. Project Identity & Snapshot

* **Project Name:** [TODO: Project Name]
* **Current Version / Milestone:** [TODO: e.g. v0.1.0-alpha]
* **Repository Root:** [TODO: Absolute or relative root]
* **Primary Framework & Stack:** [TODO: e.g. Next.js 15, TypeScript 5, Tailwind CSS, PostgreSQL]

---

## 2. Key Architecture & Design Conventions

* **Code Style:** Strict TypeScript, explicit return types on public functions, no `any`.
* **Folder Structure:** Feature-sliced or domain-modular organization.
* **Component Pattern:** Server Components by default; `"use client"` only for small interactive islands.
* **State Management:** URL state and server cache over complex global client stores.

---

## 3. Important Decisions & Invariants

* **Invariant 1:** [TODO: e.g. All API endpoints must enforce tenant boundary check]
* **Invariant 2:** [TODO: e.g. Database migrations are strictly forward-only and backward-compatible]
* **Invariant 3:** [TODO: e.g. Never bypass or mock auth in production builds]

---

## 4. Current Work State & Known Roadblocks

* **Currently Active Task:** [TODO: e.g. TASK-201 User Signup implementation]
* **Last Completed Task:** [TODO: e.g. TASK-103 Scaffolding & DB connection]
* **Known Gotchas / Workarounds:** [TODO: Document any subtle bugs or third-party API quirks]

