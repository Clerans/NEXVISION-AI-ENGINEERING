---
name: performance-audit
description: Audits Core Web Vitals (LCP, INP, CLS), hero image optimization, font self-hosting, third-party script deferral, bundle splitting, and layout stability against PERFORMANCE.md standards.
---

# Performance Audit Skill

## 1. Description & Scope
Audits front-end performance and page speed targets defined in `seo-rules/PERFORMANCE.md` (Core Web Vitals: LCP ≤ 2.5s, INP ≤ 200ms, CLS ≤ 0.1). Enforces real empirical measurements over unverified claims, optimizes the Largest Contentful Paint (LCP) element, self-hosts typography, and eliminates render-blocking resources.

## 2. Trigger Conditions
- Triggered when optimizing load times, profiling page performance, or validating pre-launch speed.
- Triggered on commands: "performance audit", "check web vitals", "audit page speed", "optimize LCP".

## 3. Required Inputs
- Target page URL or local development server.
- Performance criteria from `seo-rules/PERFORMANCE.md`.

## 4. Tool Requirements
- Playwright MCP / Chrome DevTools performance profiler.
- Bundle analysis tools (`run_command` with Lighthouse CLI or next-bundle-analyzer).

## 5. Execution Instructions
1. **Identify the Measured LCP Element:** Profile page on mobile viewport (~412px width). Identify the primary element (typically hero image or hero heading).
2. **Hero Image Optimization Audit:**
   - Confirm hero image is a real `<img>` element in server HTML (not CSS `background-image`).
   - Confirm hero image uses `loading="eager"` and `fetchPriority="high"`.
   - Confirm accurate `sizes` attribute matches actual rendered viewport width.
   - Verify only ONE image per page has high fetch priority.
   - Verify image dimensions: compressed WebP/AVIF, source width ≤ 1600px, target size ≤ 150 KB.
3. **Typography & Font Audit:**
   - Confirm fonts are self-hosted via framework font loader (`next/font`), preloaded, and limited to at most 2 font families.
   - Confirm no render-blocking external font `@import` or Google Fonts `<link>` chains.
4. **Layout Stability (CLS) Audit:**
   - Verify all images, video embeds, and dynamic widgets have explicit `width`/`height` or aspect-ratio CSS containers.
   - Confirm zero sudden layout shifts after hydration.
5. **Script Loading Strategy:**
   - Confirm analytics and marketing pixels load with `defer`, `lazyOnload`, or `afterInteractive`.
   - Confirm interactive maps or video embeds use click-to-load placeholders.
6. **Empirical Measurement:** Run live audit and record actual numeric scores. Never claim a performance score without real measurement data.

## 6. Expected Outputs
- Performance audit report with measured LCP, CLS, INP, image payload weights, and font preloading checks.
- Concrete remediation diffs for oversized images or missing layout dimensions.

## 7. Error Handling
- If network throttling is unavailable, clearly document that measurements were conducted on unthrottled local connection.
- If lab score diverges from real user targets, prioritize real user experience and accessibility over synthetic scores.

## 8. Safety Boundaries
- Never remove essential user features or degrade accessibility to artificially increase a synthetic performance score.

## 9. Verification Criteria
- Mobile LCP ≤ 2.5s and CLS ≤ 0.1 verified with empirical profiler trace.
- All source images verified under 200 KB.

