# SEO Website Rules (always follow when building or editing a website)

Full rule files live in `seo-rules/` at the project root. Read the relevant one before touching that area:

- @../../seo-rules/START-HERE.md
- @../../seo-rules/SEO-TECHNICAL.md (URLs, titles, meta, headings, canonicals, robots, sitemap, redirects, 404, links, breadcrumbs)
- @../../seo-rules/RENDERING.md (server HTML first, client components, static vs dynamic, animations)
- @../../seo-rules/PERFORMANCE.md (Core Web Vitals, LCP hero image, images, fonts, scripts)
- @../../seo-rules/SCHEMA.md (JSON-LD structured data)
- @../../seo-rules/ACCESSIBILITY.md (WCAG 2.2 AA)

## Core rules

1. Follow all five rule files for every page and every change. If a request conflicts with a rule, say so and ask before breaking it.
2. Default stack: Next.js (App Router), TypeScript, Tailwind CSS, latest security-patched versions, unless I choose otherwise. If a tool or stack cannot follow a rule, name the rule and explain why.
3. Never invent business facts: names, addresses, phone numbers, emails, prices, opening hours, reviews, ratings, results, awards, qualifications, team members, client names.
4. Missing information does not stop the build. Use clearly marked placeholders like `[Your phone number]`, keep a list, and show the list after every task. Never use lorem ipsum or fake details that look real.
5. Never rewrite content I wrote or approved. If it breaks a rule, report it instead.
6. Preview and test sites are never indexed: Private staging uses HTTP auth/IP allowlist; public preview uses `noindex, nofollow` headers/meta with crawling allowed in robots.txt so search engines discover and honor the `noindex` directive (controlled by an env variable such as `SITE_ENV=production`).
7. Server HTML first: title, meta, canonical, H1/headings, all text, links, alt text and JSON-LD must be in the HTML the server sends. No `"use client"` on whole pages or layouts. No content fetched in `useEffect`.
8. One page registry (e.g. `src/lib/pages.ts`) feeds metadata, sitemap and breadcrumbs. The sitemap is generated, never hand-written.
9. Structured data: JSON-LD only, one `@graph` per page, built by one helper module, rendered in a Server Component. Never add FAQPage, HowTo, WebSite+SearchAction, or self-serving Review/AggregateRating markup.
10. Hero/LCP image: real image, `loading="eager"`, `fetchPriority="high"`, accurate `sizes`, no entrance animation. Only one high-priority image per page.
11. Content never starts hidden (no `opacity: 0` waiting for JS). Respect `prefers-reduced-motion`.
12. Accessibility: one H1, no skipped heading levels, visible focus, 4.5:1 text contrast, labelled form fields, keyboard-operable everything, alt text for meaningful images and `alt=""` for decorative ones.

## After every task, report

1. Pages added or changed, with URLs
2. Title, meta description and canonical of each page
3. The H1 of each page
4. The LCP element of each page and how it loads
5. Structured data added to each page
6. Whether each page is indexable and in the sitemap
7. Images added, with file names and alt text
8. Open placeholders I must replace
