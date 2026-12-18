> Status: Current | Last updated: 2026-12-18

# Web deployment

The DevOps copy uses the [root Docker stack](../../../docker/README.md). In containers, `INTERNAL_API_BASE_URL` supplies the server-side BFF upstream. `WEB_PUBLIC_ORIGIN` sets the canonical browser origin for CSRF checks behind the local gateway. Browser requests to the status API use the existing same-origin `/api/proxy/v1/health` route. The public footer release label comes from `messages/en.json` and `messages/ur.json`; update both in the reviewed version-release change, then publish the corresponding immutable image SHA.

Use Node 22 as pinned by the Dockerfile. Start the backend separately, copy [.env.example](../.env.example) to `.env.local`, and run `npm run dev -- --port 3001`.

| Variable                     | Use                                                                                                                                        |
| ---------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------ |
| `INTERNAL_API_BASE_URL`      | BFF server upstream. Use `http://localhost:3000` locally or `http://backend:3000` on the Compose network.                                  |
| `NEXT_PUBLIC_API_BASE_URL`   | Browser-visible upstream for the public status probe and server fallback when the internal URL is unset. Set it at build time.             |
| `NEXT_PUBLIC_DEFAULT_LOCALE` | Declared public config and Docker build argument. The next-intl request configuration currently defaults to English and reads `hd_locale`. |
| `NODE_ENV`                   | Selects runtime behavior and API URL defaults. Docker sets production.                                                                     |

Use `npm run build` and `npm start` for a Node deployment. [Dockerfile](../Dockerfile) builds standalone Next output and runs `node server.js` as a non-root user, checking `/` for container health. [Compose](../docker-compose.yml) publishes port 3001 and joins the external `healthdastaan-net` network. Set the public URL to a browser-reachable origin and enable HTTPS for production auth cookies. [Vercel configuration](../vercel.json) sets Next.js build and response headers. The [CI workflows](../.github/workflows) cover lint, typecheck, formatting, unit and E2E tests, production and Docker builds.

## Markdown link verification

The `Documentation` workflow runs `Markdown internal links` (`markdown-links`) on pushes, pull requests, and manual runs. Lychee checks repository-local Markdown links and heading anchors offline. A broken link fails the job.

## Browser CI

The Playwright workflow points both backend API URL variables at a loopback address. Tests exercise the same-origin application using controlled responses. Prettier accepts the checkout line ending on both Windows and GitHub-hosted Linux runners.
