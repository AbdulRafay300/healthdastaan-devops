# CI/CD and reviewed releases

`.github/workflows/cicd.yml` runs pull-request checks for `development` and `main`; a push to `main` after review builds, scans, publishes and deploys. The workflow uses GitHub-hosted runners only, pins each action to a full commit SHA, disables checkout credential persistence, and grants package-write and OIDC permissions only to the jobs that need them. Pull-request jobs have read-only repository permissions and no AWS or package-publish credentials.

## Validation and package release

PR checks install lockfile dependencies on Node `22.22.3`, lint/type-check/test backend, web and admin, and run the pinned Flutter test image. Eleven Docker targets are built for PRs: backend, AI, web, admin, mobile web, PostgreSQL, migration, MinIO, MinIO initialization, FHIR and the local gateway. Trivy emits one JSON report per image, uploaded even if the vulnerability gate fails. Run 50388619150 completed the application checks but failed the HIGH/CRITICAL image threshold; its sanitized findings are indexed in [the security remediation record](../evidence/security/trivy-remediation.md). The report artifact now preserves full JSON for later review. The seven moderate advisories recorded in the Task 2.2 baseline remain tracked; npm audit after the current lockfile changes reports 13 moderate and one low finding in the backend package tree, while web and admin report zero. A fresh workflow scan is required to determine the post-remediation image outcomes.

Only the trusted `main` push job has `packages: write`. It scans the locally built image and publishes immutable `sha-<full-commit-sha>` plus moving `latest` tags to the existing private `ghcr.io/abdulrafay300/healthdastaan-devops-*` packages. No package visibility change is performed. Web, admin and Flutter API origins are built from the non-secret `HD_DEVOPS_DOMAIN` repository variable.

## AWS OIDC and fixed SSM command prerequisites

The intended OIDC trust is limited to this repository's immutable subject and its `production` GitHub environment, which permits deployments from `main`. Authenticated CloudShell verified the fixed `HDDevOpsDeployRelease` document and the IAM role. The attached policy limits document invocation to the verified project-tagged instance and readback to `GetCommandInvocation` in Singapore. The corrected trust template merged in PR #5, but the live role has not yet been updated. See the [sanitized release record](../evidence/phase-4/verification.md).

Before enabling the workflow, an administrator must verify the current role and document permissions with IAM Access Analyzer and positive/negative simulations. The existing instance must have a working SSM agent and the reviewed document must invoke only `/opt/hd-devops/scripts/aws/deploy-release.sh`. The latest reviewed `charts/healthdastaan` and release script must be installed there through the already documented authenticated maintenance channel. No EC2 provisioning, SSH port exposure, self-hosted runner, long-lived AWS key, or broad SSM document is involved.

Repository variables:

- `AWS_DEPLOY_ROLE_ARN` is set to the verified scoped role.
- `AWS_K3S_INSTANCE_ID` is set to the verified tagged evaluation instance registered with SSM.
- `HD_DEVOPS_DOMAIN` is set to the existing public HTTPS hostname.

The automated application release retains the existing PostgreSQL StatefulSet image through `--reuse-values`. Before updating that image separately, verify the live database's locale and rehearse a recoverable backup restore in a disposable environment. The clean Trivy result and fresh bootstrap of the Alpine candidate do not establish compatibility with the existing glibc database. [PostgreSQL verification and limits](../evidence/security/trivy-remediation.md)

The main deployment job derives the semantic version from the reviewed UI label, starts a timestamped public HTTPS probe, and invokes `HDDevOpsDeployRelease` with a full-SHA tag and version. The script uses Helm 4's `--rollback-on-failure --wait=watcher --wait-for-jobs` for the existing release. The availability gate requires at least two successful samples with zero failures. The workflow verifies all three frontend URLs, API readiness and RLS, version, the HTTPS redirect on port 443 and the exact UI label. Screenshots and probe data are retained for 30 days. [Helm upgrade flags](https://helm.sh/docs/helm/helm_upgrade/)

## Current activation state

GitHub enforced the required checks and independent approvals on promotion PR #4. The main run published all 11 image tag pairs after project package permissions were corrected. AWS denied the OIDC assumption in the deployment job. PR #5 merged the corrected exact immutable production subject into `development`; this repository merge did not change the live role. A non-root IAM administrator must apply the reviewed trust to the existing role before retrying only the failed deployment job. The node has the reviewed release files and the HTTPS redirect correction. See the [main release status](../evidence/phase-4/verification.md).
