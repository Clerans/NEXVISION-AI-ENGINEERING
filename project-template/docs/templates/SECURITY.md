# Project Security Policy & Controls

> **Document Status:** SKELETON / READY FOR SECURITY AUDIT  
> **Last Updated:** [TODO: Date]  
> **Target Standard:** OWASP Top 10 + CIS Baseline  

---

## 1. Threat Model & Trust Boundaries

* **Untrusted Boundaries:** Browser client, third-party webhooks, uploaded files, public query parameters.
* **Trusted Boundaries:** Server-side application process, secured database network, VPC-internal services.
* **Rule:** Never trust input from the client. Every boundary crossing requires strict validation and sanitization.

---

## 2. Authentication & Session Security

* **Password Hashing:** Argon2id or bcrypt (cost factor >= 12).
* **Session Storage:** `HttpOnly`, `Secure`, `SameSite=Lax` cookies; maximum lifetime 7 days with sliding expiration.
* **MFA Support:** [TODO: State whether TOTP or WebAuthn is supported].
* **Brute Force Protection:** IP and account-level login attempt rate limiting (5 attempts per 15 minutes before lock).

---

## 3. Data Protection & Secrets Management

* **Encryption in Transit:** Strict TLS 1.3 enforced on all external endpoints; HSTS header enabled (`max-age=31536000; includeSubDomains; preload`).
* **Encryption at Rest:** AES-256 for database storage and object backups.
* **Secrets Handling:** Secrets injected exclusively via environment variables; never hardcoded, never logged, never committed.
* **Leak Remediation Protocol:** In the event of an exposed key, immediately revoke, rotate, and verify git history.

---

## 4. HTTP Security Headers

```http
Strict-Transport-Security: max-age=31536000; includeSubDomains; preload
X-Content-Type-Options: nosniff
X-Frame-Options: DENY
Referrer-Policy: strict-origin-when-cross-origin
Content-Security-Policy: default-src 'self'; script-src 'self'; object-src 'none';
Permissions-Policy: camera=(), microphone=(), geolocation=()
```

---

## 5. Vulnerability Disclosure & Incident Response

* **Security Contact:** [TODO: security@yourdomain.com]
* **Reporting Channel:** PGP-encrypted email or private disclosure portal.
* **SLA:** Initial triage within 24 hours; critical remediation deployed within 72 hours.

