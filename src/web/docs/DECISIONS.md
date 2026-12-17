> Status: Current | Last updated: 2026-12-14

# Web decisions

| Decision                                                | Current disposition                                                                                                                                |
| ------------------------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------- |
| DEC-001, DEC-012, DEC-028, DEC-033                      | Use local shared UI, official brand assets, consistent workspace interactions and a shared alert provider.                                         |
| DEC-003                                                 | English and Urdu via next-intl, with root direction for RTL.                                                                                       |
| DEC-004, DEC-007–010, DEC-013, DEC-019                  | Backend owns authorization and validation. Role guards, consent-scoped services, validated forms and explicit transport errors support the web UI. |
| DEC-005                                                 | Use Node LTS, pinned to Node 22 in Docker.                                                                                                         |
| DEC-002, DEC-006, DEC-024, DEC-031, DEC-034             | Superseded by BFF HttpOnly cookies for session transport. The public status probe still uses the public URL.                                       |
| DEC-011, DEC-015–018, DEC-020–022, DEC-026–027, DEC-029 | Superseded by live practitioner and organization workspaces for web authentication scope. Patient flows are mobile.                                |
| DEC-014, DEC-023                                        | Use plain language and identify features without live integrations.                                                                                |
| DEC-025                                                 | Superseded by the live status page.                                                                                                                |
| DEC-030, DEC-032                                        | Keep the existing quality and performance tooling as described in the [readme](../README.md).                                                      |

See [architecture](ARCHITECTURE.md) for the session and route decisions in effect.

## 2026-12-13: Human-only commit authorship

Commits are authored by the human developers listed in `.githooks/allowed-identities.txt`. Coding tools do not commit, push or add co-author trailers on their own. Local hooks and the Commit Policy workflow enforce this for new commits only; existing history is left as it is. Details: [Git authorship governance](GIT_GOVERNANCE.md).

## 2026-12-14: Browser security controls instead of blocking DevTools or right-click

We enforce real HTTP/browser boundaries (`Content-Security-Policy` restricted to our own origins with `frame-ancestors 'none'`, `Strict-Transport-Security`, `X-Frame-Options: DENY`, `X-Content-Type-Options: nosniff`, `Referrer-Policy: strict-origin-when-cross-origin`, `Permissions-Policy`, `productionBrowserSourceMaps: false`, stripping `console.*` in production bundles, HttpOnly + Secure + `SameSite=Strict` BFF session cookies, `Cache-Control: no-store` on clinical SSR routes, zero CNIC/token persistence in browser storage, and 30-minute idle timeout synchronization) rather than blocking context menus (`contextmenu`), F12, or browser Developer Tools. Disabling right-click or keyboard shortcuts provides no security boundary against automated HTTP clients or proxies while breaking assistive technologies and standard accessibility workflows.
