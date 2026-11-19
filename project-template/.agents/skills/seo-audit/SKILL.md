---
name: seo-audit
description: Audits technical SEO, metadata, crawlability, indexability, structured data (JSON-LD), robots.txt, XML sitemaps, and canonical tags against the 6 core SEO rules and Google search standards.
---

# Technical SEO Audit Skill

## 1. Description & Scope
Audits web applications against Antigravity SEO engineering standards (`seo-rules/` and Google Search Central guidelines). Verifies server HTML rendering, title and meta description uniqueness, H1 hierarchy, canonical tags, Open Graph tags, JSON-LD structured data, robots.txt crawl directives, and auto-generated XML sitemaps.

## 2. Trigger Conditions
- Triggered when reviewing pages for search visibility, before publishing website changes, or after deployment.
- Triggered on commands: "seo audit", "check technical seo", "audit metadata", `/post-launch-seo`.

## 3. Required Inputs
- Target website URL or local page templates.
- Technical SEO rules from `seo-rules/` (`SEO-TECHNICAL.md`, `RENDERING.md`, `SCHEMA.md`).

## 4. Tool Requirements
- Web fetching tools (Scrapling MCP or HTTP client) to inspect raw server HTML.
- DOM and metadata parsers (`read_file`, `search_code`).

## 5. Execution Instructions
1. **Server HTML First Check:** Fetch raw server HTML (simulate "View Page Source"). Verify that title, meta description, canonical, H1, text, and JSON-LD are present before client JavaScript runs.
2. **Metadata Audit:** Verify exactly one unique `<title>` (50–60 chars), unique meta description (140–160 chars), and self-referencing absolute canonical URL per page.
3. **Headings Hierarchy:** Verify exactly one H1 per page, followed by properly nested H2 and H3 tags without level skips.
4. **Structured Data Validation:** Parse JSON-LD `<script type="application/ld+json">`. Confirm single `@graph` structure with absolute `@id` links (Organization, WebSite, BreadcrumbList). Verify absence of forbidden self-serving reviews or deprecated HowTo/FAQPage schemas.
5. **Staging & Preview Protection:** Verify that preview environments are protected with `X-Robots-Tag: noindex, nofollow` while allowing crawl in robots.txt so search engines can read the directive. Ensure private staging uses HTTP auth.
6. **Robots.txt & Sitemap:** Verify `robots.txt` points to `sitemap.xml`. Verify `sitemap.xml` contains only indexable 200 URLs with canonical links.
7. **Report:** Output the standard 8-item post-task report.

## 6. Expected Outputs
- Structured SEO audit report covering Title, Meta, Canonical, H1, LCP Element, Schema, Indexability, and open placeholders.
- Pass/Fail scorecard against all 5 technical SEO rule files.

## 7. Error Handling
- If page returns 404 or redirect loop, identify broken link source in page registry.
- If JSON-LD contains syntax errors, output corrected JSON schema block with line numbers.

## 8. Safety Boundaries
- Never invent business facts (opening hours, ratings, addresses, phone numbers).
- Never modify user-approved copy or metadata without explicit consent.

## 9. Verification Criteria
- 100% of tested marketing pages pass server HTML presence test.
- Zero duplicate titles or canonical mismatches across page registry.

