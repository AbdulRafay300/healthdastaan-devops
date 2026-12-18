# Live version-change exercise

## Starting evidence

The current public site was captured on 2026-12-19 at [`evidence/phase-4/before.png`](../evidence/phase-4/before.png). Browser automation received HTTP 200 from the owner-provided HTTPS homepage. The current public page does **not** display the new footer version label yet; that code exists only in the reviewed feature-branch changes. This screenshot is a genuine pre-deployment baseline, not evidence of a completed version-change exercise.

## Required reviewed change

After the CI workflow is reviewed and enabled, its initial trusted deployment must establish the `App Version: v1.0.0` baseline. Then create a separate feature branch and PR that changes both locale strings to exactly `App Version: v1.0.1 - Live Change Verified`. Do not change backend/API version metadata independently. Require CI and an independent review, then merge through the protected branch process. The `main` workflow will publish all image tags, deploy via the fixed SSM document and automatically capture the before/after public pages plus a two-second HTTPS probe during rollout.

Count the actual HTTP samples and failures in the generated artifact. Claim only measured availability for this single-node rollout; do not call it zero downtime if any sample fails, and do not imply resilience to instance failure. The final artifact must contain the committed SHA, image tags, SSM result, readiness/version response, HTTPS redirect checks, timestamps, and genuine before/after screenshots. No such deployment artifact exists yet because the OIDC/SSM administrator setup and reviewed PR are still pending.
