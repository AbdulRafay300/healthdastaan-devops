# Task 2.3 AWS K3s evidence register

Status: **pre-deployment preparation only**. No AWS credentials were attempted, no AWS API calls or resource changes were made, and no screenshots or live verification logs exist yet. Do not represent this folder as deployment evidence.

## Prepared artifacts

- `aws/k3s/stack.yaml`: tagged isolated single-node VPC/EC2 K3s CloudFormation template, encrypted gp3 volume, public web ingress ports only, and an ephemeral keypair usable only through SSM port forwarding.
- `aws/iam/`: account-ID-placeholder drafts for scoped CloudFormation execution, trust and operator permissions.
- `scripts/aws/preflight-k3s.sh`: read-only CloudShell capacity-offering, type, AMI and quota check.
- `scripts/aws/provision-k3s.sh`: approval-gated provisioning script; not executed.
- `scripts/aws/Publish-Images-GHCR.ps1`: private immutable image preparation/publication; not executed. Requires separate approval to publish.
- `scripts/aws/deploy-k3s.sh`: generated synthetic credentials and chart install; not executed.
- `scripts/aws/verify-k3s.sh`: sanitized operational snapshot; not executed.
- `docs/aws-k3s.md`: prerequisites, cost assumptions, CloudShell steps, security and recovery/teardown guidance.

## Pending live evidence

After owner approval and actual deployment, place only necessary sanitized screenshots in `screenshots/` (nodes, ready workload replicas, ClusterIP services, Ingress/TLS, bound PVCs and the running application). The verification script writes `verification-<UTC timestamp>.txt` here. Review all output before sharing and redact public IP/domain/account identifiers if they should remain private. Never save `.env` files, Kubeconfigs, credentials, Secret manifests, tokens, private keys, CloudShell history or raw sensitive logs here.

## Current assessment

- PR #2: merged to development; AWS branch starts at `33dd913`.
- AWS readiness and capacity: **BLOCKED/unverified** until CloudShell preflight; local expired AWS token must not be retried. AZ offering is not a capacity reservation.
- Free DNS hostname: **PREPARED** using sslip.io derived from the assigned node IPv4; no manual DNS record or certificate upload is needed. A custom controlled domain remains optional. Certificate contact email is still required before deployment.
- IAM: **BLOCKED** pending account administrator review/simulation and restricted role creation.
- GHCR: **BLOCKED** pending approved image publication and private packages.
- Deployment, URLs, workload health, authentication, persistence and recovery: **NOT RUN**.
- Cost: estimated seven-day base is USD $22.72 (EC2 $20.11 + gp3 $1.77 + IPv4 $0.84); with a prorated $10/month monitoring planning allowance it is $25.02 (monitoring is deferred). The 730-hour monthly base is $98.71. Owner-reported credits are $115.02. Excludes egress, tax, snapshots, domains and unrelated account usage; CloudShell/account billing confirmation is still required.

Known limits retained: AI inference HTTP 501, incomplete admin MFA verification, seven moderate dependency advisories. Automated GHCR publishing is pending Task 2.4.
