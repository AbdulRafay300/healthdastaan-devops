# Live version-change exercise

## Starting evidence

Browser automation captured the public HTTPS homepage with HTTP 200 on 2026-12-19. The deployed page has no version footer. The v1.0.0 footer was reviewed and promoted to protected `main` in PR #4, but automatic deployment stopped before SSM at AWS OIDC role assumption. The corrected immutable-subject trust template merged into `development` in PR #5; the live role still needs its exact trust update. [Existing public homepage capture](../evidence/phase-4/before.png) · [API v1.0.0 baseline](../evidence/phase-4/public-api-version-before.png)

## Required reviewed change

The trusted deployment must first establish the `App Version: v1.0.0` baseline. [PR #6](https://github.com/AbdulRafay300/healthdastaan-devops/pull/6) proposes the separate change to both locale strings and the focused footer assertion: `App Version: v1.0.1 - Live Change Verified`. Keep it out of `main` until the baseline is deployed and captured. Do not change backend/API version metadata independently. Require CI and an independent review, then merge through the protected branch process. The `main` workflow will publish image tags, deploy via the fixed SSM document and automatically capture the before/after public pages plus a two-second HTTPS probe during rollout.

Count the actual HTTP samples and failures in the generated artifact. Claim only measured availability for this single-node rollout; do not call it zero downtime if any sample fails, and do not imply resilience to instance failure. The final artifact must contain the committed SHA, image tags, SSM result, readiness/version response, HTTPS redirect checks, timestamps, and genuine before/after screenshots. No successful deployment artifact exists yet because the live AWS role trust still rejects GitHub's immutable OIDC subject.
