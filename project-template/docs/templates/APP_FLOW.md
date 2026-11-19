# Application Flow & Screen Map

> **Document Status:** SKELETON / READY FOR ROUTE MAPPING  
> **Last Updated:** [TODO: Date]  
> **Project Name:** [TODO: Project Name]  

---

## 1. Global Sitemap & Route Hierarchy

```
/ (Home / Landing Page)
├── /login (Authentication)
├── /register (Sign Up)
├── /forgot-password
├── /dashboard (Protected User Home)
│   ├── /settings (Account & Profile)
│   ├── /billing (Subscription & Invoices)
│   └── /[TODO: Feature Area 1]
├── /legal
│   ├── /privacy-policy
│   └── /terms-of-service
└── /404 (Not Found)
```

---

## 2. Core User Journeys

### Journey 1: New User Onboarding Flow
1. User lands on `/` and clicks **[Get Started]**.
2. Directed to `/register`; enters email and password.
3. System sends verification email; user sees `/verify-email`.
4. User clicks link; authenticated and redirected to `/onboarding`.
5. User completes profile setup; redirected to `/dashboard`.

### Journey 2: Primary Value Workflow
1. User navigates to `/[TODO: Core Workflow URL]`.
2. Initiates action by submitting form data or file.
3. System displays loading state with progress indicator.
4. On success, user views result screen and receives confirmation.
5. On error, user sees actionable error state with retry button.

---

## 3. UX State Specifications

| Route | Empty State | Loading State | Error State | Success / Final State |
|---|---|---|---|---|
| `/dashboard` | "No projects yet. Create your first project." | Skeleton card placeholder | "Failed to load dashboard. [Retry]" | Data grid with active projects |
| `/billing` | "No payment methods on file." | Spinner overlay | "Payment processor error." | Active plan details + invoice list |
| `/[TODO: Feature]` | [TODO: Empty state copy] | [TODO: Loading component] | [TODO: Error recovery action] | [TODO: Success display] |

---

## 4. Redirects & Access Control Routing

* **Unauthenticated User on Protected Route:** Redirect to `/login?redirectTo=[currentPath]`.
* **Authenticated User on `/login` or `/register`:** Redirect directly to `/dashboard`.
* **Invalid or Deleted Resource:** Redirect or render real 404 with navigation back to safety.

