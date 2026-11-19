---
description: Browser-test the running app with Playwright MCP (load, console, network, responsive, scroll hero). Read-only.
---

# Test With Playwright MCP

Do not modify any project files in this workflow. Report issues and capture screenshots of important failures.

1. Ask me for the URL to test (for example `http://localhost:3000`, a preview URL or the live site). If it is local, check the dev server is running (`npm run dev`) and tell me to start it if not.
2. Confirm Playwright MCP tools are available. If not, tell me to check the MCP manager (Playwright must be inside `mcpServers` in `mcp_config.json`) and stop.
3. Load check: page loads, console errors, failed network requests, broken images.
4. Interaction check: navigation links, buttons, forms (use dummy data only), 404 page for a made-up URL.
5. Responsive check at 1440x900, 1920x1080, 1024x768, 768x1024, 390x844, 375x812: overflow, clipping, navigation, images, spacing, typography, mobile layout.
6. If the page has a scroll-driven hero: scroll slowly through the whole hero and verify animation progress, frame loading, broken URLs, console errors on desktop and mobile.
7. Report a table of issues (severity, page, viewport, evidence/screenshot, suggested fix). Do not fix anything unless I ask.
