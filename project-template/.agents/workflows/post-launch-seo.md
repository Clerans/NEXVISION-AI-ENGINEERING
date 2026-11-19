---
description: After deployment - Search Console, sitemap, indexing checks, structured data, Open Graph, GEO readiness, analytics
---

# Post-Launch SEO and Indexing

Ask me for the live production domain first. Verify against the live URL, not local code. Some steps are Google-side and only I can do them (account sign-in, DNS changes). For those, give me exact instructions and wait.

1. **Preflight.** On the live domain confirm HTTPS works, one canonical domain (www vs non-www) with the other redirecting permanently, the homepage is public, and the site is not `noindex` (check robots meta, headers and `robots.txt`).
2. **Search Console.** Guide me: add a Domain property for the root domain, copy the TXT value, add it at my DNS provider, click Verify. Tell me not to delete the TXT record. (URL-prefix property alternatives: meta tag or HTML file.)
3. **Sitemap.** Fetch `/sitemap.xml` and check it lists only canonical, indexable, 200-status public URLs (no noindex, redirects, login-only or duplicates). Guide me to submit it under Sitemaps. Remind me submission does not mean instant indexing.
4. **Indexing checks.** Check `robots.txt` (allow crawling, lists sitemap), canonical tag on key pages, and rendered content. Tell me to use URL Inspection for any URL that is not indexed. Indexed does not mean ranking.
5. **On-page basics.** Unique title and meta description, one H1 and clear hierarchy, visible crawlable text, descriptive internal links, alt text, stable URLs. Cross-check with `seo-rules/SEO-TECHNICAL.md`.
6. **Structured data.** Confirm JSON-LD in page source matches visible content and `seo-rules/SCHEMA.md`. Tell me to run the Rich Results Test and fix errors. Remember structured data only makes a page eligible; it does not guarantee rich results or ranking.
7. **Open Graph.** Check `og:title`, `og:type`, `og:url`, `og:image` (absolute HTTPS URL, 1200x630, dedicated image per important page) plus Twitter tags. If previews look stale, tell me to use the platform's refresh/debug tool.
8. **GEO / AI search readiness.** No special tag exists. Check crawlable original content, clear headings, consistent business info, strong internal linking. Do not add `llms.txt` as a Google requirement, do not chunk content for AI, do not mass-produce thin pages.
9. **Analytics.** Guide me to create a GA4 property and web data stream, install the tag with `next/script` (`afterInteractive`/`lazyOnload`), then confirm collection in real-time reports.
10. **Report.** List each step as DONE (with evidence), WAITING ON ME, or FAILED, with the next action.
