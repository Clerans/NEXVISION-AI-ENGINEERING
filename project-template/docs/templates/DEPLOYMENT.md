# Deployment & Operational Runbook

> **Document Status:** SKELETON / READY FOR OPS DEFINITION  
> **Last Updated:** [TODO: Date]  
> **Production Target:** [TODO: e.g. Vercel / Railway / AWS]  

---

## 1. Environments & Infrastructure Topology

| Environment | Purpose | URL / Host | Branch Trigger | Access Control |
|---|---|---|---|---|
| **Local Dev** | Development & unit testing | `localhost:3000` | N/A | Developer workstation |
| **Preview** | Feature branch validation | `*.preview.domain.com` | Pull Requests | Public with `X-Robots-Tag: noindex, nofollow` |
| **Staging** | Pre-release rehearsal | `staging.domain.com` | `develop` | Private (HTTP Basic Auth / IP Allowlist) |
| **Production** | Live user traffic | `domain.com` | `main` | Public (`index, follow`), WAF protected |

---

## 2. Release & Deployment Pipeline

```mermaid
graph LR
    Push["Git Push to main"] --> CI["GitHub Actions CI Gates"]
    CI --> Build["Build & Container Packaging"]
    Build --> Migrate["Run Database Migrations"]
    Migrate --> Health["Health Probe Check"]
    Health --> Traffic["Route Live Traffic (Zero Downtime)"]
    Health -- Fails --> Rollback["Automatic Rollback"]
```

---

## 3. Database Migration Protocol

1. **Non-Breaking Migrations:** Always use expand-and-contract patterns (e.g. add nullable columns first, deploy code, backfill data, make required).
2. **Pre-Deployment Backup:** Trigger snapshot backup before applying migrations in production.
3. **Rollback Strategy:** Provide verified down-migration script for every migration.

---

## 4. Rollback & Emergency Recovery

* **Immediate Traffic Rollback:** Revert deployment to last known-good revision via hosting dashboard or CLI in < 60 seconds.
* **Database Rollback:** Apply reverse migration or restore from point-in-time snapshot.
* **Post-Incident Review:** Document root cause, detection time, recovery duration, and preventive actions in `docs/DECISIONS.md`.

