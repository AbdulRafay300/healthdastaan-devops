> Status: Current | Last updated: 2026-12-13

# Web local verification

## Git hooks

Run `powershell -ExecutionPolicy Bypass -File scripts\setup-git-hooks.ps1` on Windows or `sh scripts/setup-git-hooks.sh` on Linux and macOS once per clone. It points this clone at the authorship hooks in `.githooks/` and checks that your Git email is allowed. See [Git authorship governance](GIT_GOVERNANCE.md).

## S2-4 verification

ESLint and TypeScript passed. Vitest passed all 79 tests. The S2-4 production build passed. Playwright passed all 16 tests against a locally started production build with mocked onboarding responses and an isolated loopback API setting. No live OTP delivery, credential upload and review, or authenticated dashboard data was verified.

## Playwright fixture port

The local E2E API fixture binds to `127.0.0.1:3201`, outside the Windows excluded port range that includes 3101. Playwright configures the web app to use the same fixture URL.

## 2026-12-09 verification

`npm run lint`, `npm run typecheck`, `npm test` (14 files, 85 tests), `npm run test:e2e` (35 tests), `npm run build`, and `npm run format:check` passed in the Windows development worktree. E2E uses the synthetic loopback API fixture; no live service was contacted.
