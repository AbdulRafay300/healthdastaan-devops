# CI/CD and reviewed releases

`.github/workflows/cicd.yml` runs pull-request checks for `development` and `main`; a push to `main` after review builds, scans, publishes and deploys. The workflow uses GitHub-hosted runners only, pins each action to a full commit SHA, disables checkout credential persistence, and grants package-write and OIDC permissions only to the jobs that need them. Pull-request jobs have read-only repository permissions and no AWS or package-publish credentials.

## Validation and package release

PR checks install lockfile dependencies on Node `22.22.3`, lint/type-check/test backend, web and admin, and run the pinned Flutter test image. Eleven Docker targets are built for PRs: backend, AI, web, admin, mobile web, PostgreSQL, migration, MinIO, MinIO initialization, FHIR and the local gateway. Trivy emits one JSON report per image, uploaded even if the vulnerability gate fails. Run 50388619150 completed the application checks but failed the HIGH/CRITICAL image threshold; its sanitized findings are indexed in [the security remediation record](../evidence/security/trivy-remediation.md). The report artifact now preserves full JSON for later review. The seven moderate advisories recorded in the Task 2.2 baseline remain tracked; npm audit after the current lockfile changes reports 13 moderate and one low finding in the backend package tree, while web and admin report zero. A fresh workflow scan is required to determine the post-remediation image outcomes.

Only the trusted `main` push job has `packages: write`. It scans the locally built image and publishes immutable `sha-<full-commit-sha>` plus moving `latest` tags to the existing private `ghcr.io/abdulrafay300/healthdastaan-devops-*` packages. No package visibility change is performed. Web, admin and Flutter API origins are built from the non-secret `HD_DEVOPS_DOMAIN` repository variable.

## AWS OIDC and fixed SSM command prerequisites

No AWS API or credential is used from this workstation. An account administrator must validate and install `aws/iam/hd-devops-github-deploy-trust-policy.json`, `aws/iam/hd-devops-github-deploy-policy.json`, and `aws/ssm/HDDevOpsDeployRelease.yaml`. The OIDC trust is limited to this repository's `production` GitHub Environment. Configure that Environment to accept deployments from `main` only; configure required reviewers if a deliberate deployment approval gate is desired. The role can invoke one named SSM document and only a project-tagged instance in Singapore, and can read command status. It cannot send arbitrary shell commands, change IAM, or alter the instance.

Before enabling the workflow, an administrator must verify the current role and document permissions with IAM Access Analyzer and positive/negative simulations. The existing instance must have a working SSM agent and the reviewed document must invoke only `/opt/hd-devops/scripts/aws/deploy-release.sh`. The latest reviewed `charts/healthdastaan` and release script must be installed there through the already documented authenticated maintenance channel. No EC2 provisioning, SSH port exposure, self-hosted runner, long-lived AWS key, or broad SSM document is involved.

Set these non-secret repository variables after administrator setup:

- `AWS_DEPLOY_ROLE_ARN` — the exact OIDC role ARN.
- `AWS_K3S_INSTANCE_ID` — the existing tagged evaluation node.
- `HD_DEVOPS_DOMAIN` — the deployed public HTTPS hostname.

The main deployment job derives the semantic version from the reviewed UI label, starts a timestamped public HTTPS probe, and invokes `HDDevOpsDeployRelease` with a full-SHA tag and version. The fixed script verifies argument patterns, sets the K3s `KUBECONFIG`, and runs Helm with `--atomic --wait --wait-for-jobs`. A failed rollout returns a failed SSM status and Helm rolls back to the previous release. The pipeline verifies all three frontend URLs, API readiness and RLS booleans, API version, HTTP-to-HTTPS redirects on port 443, exact UI label, and public sample availability; screenshots and sanitized probe data are workflow artifacts retained for 30 days.

## Current activation state

The workflow has run on PR #3, but no successful full image-validation run exists yet. It cannot publish or deploy until image gates pass and the workflow is reviewed and merged through the protected branch process, GitHub's `production` Environment is restricted to `main`, the three variables are configured, and the account administrator has approved the narrowly scoped role and fixed SSM document. The current workstation AWS session expired previously; do not retry local AWS login. The public deployment currently returns 200 over HTTPS, while HTTP redirects still advertise port 8443; the workflow includes the corrected 443 verification and will fail closed until the reviewed chart fix is deployed.
