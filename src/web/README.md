> Status: Current | Last updated: 2026-12-05

# HealthDastaan Web

Public site and professional workspaces for practitioners and organization staff.

```powershell
npm ci
Copy-Item .env.example .env.local
npm run dev -- --port 3001
```

Run the local backend on port 3000. Configure `INTERNAL_API_BASE_URL`, `NEXT_PUBLIC_API_BASE_URL`, `NEXT_PUBLIC_DEFAULT_LOCALE`, and `NODE_ENV` as described in [deployment](docs/DEPLOYMENT.md).

Use `npm run lint`, `npm run typecheck`, `npm test` (Vitest), `npm run test:e2e` (Playwright), `npm run build`, and `npm start`. Other scripts are `test:watch`, `format`, `format:check`, `docker:up`, `docker:down`, and `docker:dev`.

[Web docs](docs/README.md) · [Changelog](CHANGELOG.md) · [Backend hub on GitHub](https://github.com/aabdulrafay/healthdastaanbackend/blob/development/docs/README.md)

For a sibling backend checkout, open `../healthdastaanbackend/docs/README.md` locally.
