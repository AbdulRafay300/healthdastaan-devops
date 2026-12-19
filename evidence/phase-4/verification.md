# Phase 2 live release evidence

## Reviewed release

- [PR #3](https://github.com/AbdulRafay300/healthdastaan-devops/pull/3) merged into `development` at `49a53c470c8fe03c0a2e72525c5c2afe022d936a`.
- [PR run 50408997523](https://github.com/AbdulRafay300/healthdastaan-devops/actions/runs/50408997523) passed all three application check jobs and all eleven image builds and Trivy gates. The push and deploy jobs are main-only. [Successful PR checks](pr-ci-50408997523.png)
- [Promotion PR #4](https://github.com/AbdulRafay300/healthdastaan-devops/pull/4) was independently approved and merged into protected `main` at `1a915e83b7828b8b4a6f3870936de3209d16a1a1`. [Approved and merged PR](pr-4-approved-and-merged.png)

## AWS release prerequisites

The existing evaluation instance was verified by its project tag and online Systems Manager registration. IAM Access Analyzer accepted the GitHub OIDC trust and the release policy. Eight policy simulations and six attached-role checks passed. The role can invoke only the fixed `HDDevOpsDeployRelease` document on the tagged evaluation instance and read command status in Singapore. The GitHub `production` environment permits `main`, and all three repository variables were verified. The AWS account number, credential values, and session identifiers are omitted.

The reviewed chart and release script were staged using the exact merged revision. The node verified all 16 file SHA-256 checksums and ran `bash -n` and `helm lint`. The existing PostgreSQL StatefulSet image was checked before and after staging. K3s reported one Ready node, five application Deployments at 2/2, three StatefulSets at 1/1, three Bound PVCs, and a Ready certificate. Staging only installed reviewed files for the automatic workflow.

The existing Traefik `HelmChartConfig` was corrected to target port 443. Public HTTP GET returned 301 to `https://13-229-235-189.sslip.io/` and POST returned 308 to the same request path on HTTPS. No database data, credentials or volumes were changed.

## Automatic deployment and version proof

[Main run 50414138122](https://github.com/AbdulRafay300/healthdastaan-devops/actions/runs/50414138122) triggered on the protected merge. Attempt 2 recorded ten successful image jobs. `minio-init` passed its build and Trivy scan, but GHCR rejected its push with HTTP 403. The repository had the Read role under Manage Actions access. Changing it to Write let the retried job publish successfully. The successful push logs confirm all eleven images have SHA and `latest` tags pointing to the recorded digests. [Tag evidence](ghcr-baseline-tags.txt) · [Tag screenshot](ghcr-baseline-tags.png)

The automatic deployment job in attempt 3 started but AWS rejected `sts:AssumeRoleWithWebIdentity` before the workflow could invoke SSM. The GitHub OIDC API reports `use_immutable_subject: true` with the owner and repository IDs in `sub_claim_prefix`. [PR #5](https://github.com/AbdulRafay300/healthdastaan-devops/pull/5) merged the exact immutable-subject trust template into `development` at `28c9a50e6be2799beb9228dfbf847275bb65dd3f`; this did not update the live IAM role. Applying the corrected trust needs an authorized non-root IAM administrator. The visible AWS root session was not used for this change, and the restricted operator cannot read the role. The role's permissions and the GitHub environment restriction remain in force. [GitHub OIDC reference](https://docs.github.com/en/actions/reference/security/oidc#immutable-subject-claims)

The [public API baseline](public-api-version-before.png) returned HTTP 200 and version `1.0.0`. The [existing homepage](before.png) predates the `App Version: v1.0.0` footer. [PR #6](https://github.com/AbdulRafay300/healthdastaan-devops/pull/6) passed all 14 required checks, received independent approval and merged the separate exact v1.0.1 label with a focused footer assertion into `development` at `3eb00ee9d88fd1c8610ccc6d34de96c377552371`. [Promotion PR #7](https://github.com/AbdulRafay300/healthdastaan-devops/pull/7) remains draft until the v1.0.0 UI baseline is automatically deployed and captured. The mandatory UI BEFORE, automatic rollout samples and AFTER capture remain pending.
