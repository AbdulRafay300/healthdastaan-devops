# Task 2.3 AWS K3s evidence register

Status: **pre-deployment preparation only**. No AWS credentials or API calls were used from this workstation and no resources were changed here. The owner supplied separate read-only CloudShell preflight results, recorded below; no screenshots or workload verification logs exist yet. Do not represent this folder as deployment evidence.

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
- AWS read-only preflight: **PASS (owner-reported CloudShell results)** — Singapore, `m7i-flex.large` offered, Ubuntu AMI resolved, 5-vCPU quota, zero running/pending instances at check time, and $115.02 credits reported. This does not guarantee placement capacity or freeze the credit balance. No local AWS authentication was attempted.
- Free DNS hostname: **PREPARED** using sslip.io derived from the assigned node IPv4; no manual DNS record or certificate upload is needed. A custom controlled domain remains optional. Certificate contact email is still required before deployment.
- IAM: **BLOCKED pending administrator action**. This workstation completed a local policy/template review and updated the drafts with a `Null:false` CloudFormation resource-type guard, resource-specific EC2 launch authorization, MFA-gated SSM session controls, and narrowly scoped rollback permissions. Previously reported IAM simulations apply to the earlier drafts and must be repeated against the revised policy using the exact CloudShell procedure in `docs/aws-k3s.md`. No administrator attachment or AWS validation/simulation was performed in this turn.
- GHCR: **BLOCKED** pending approved image publication and private packages.
- Deployment, URLs, workload health, authentication, persistence and recovery: **NOT RUN**.
- Cost: estimated seven-day base is USD $22.72 (EC2 $20.11 + gp3 $1.77 + IPv4 $0.84); with a prorated $10/month monitoring planning allowance plus a two-hour rolling-update overlap it is about $25.29 (monitoring is deferred). The 730-hour monthly base is $98.71. Owner-reported credits are $115.02. Excludes egress, tax, snapshots, domains and unrelated account usage.

CloudShell reported that the scripts needed CRLF-to-LF conversion. `.gitattributes` now enforces LF for Bash script extensions. The reported preflight is recorded in `preparation-validation.txt`; it is not independently verified from this workstation.

Known limits retained: AI inference HTTP 501, incomplete admin MFA verification, seven moderate dependency advisories. Automated GHCR publishing is pending Task 2.4.

## 2026-12-18 policy revision evidence

- Local review: compared EC2 `RunInstances` resource ARNs and required conditions against `aws/k3s/stack.yaml` (Canonical Ubuntu AMI, tagged instance/launch template/key pair/subnet/security group/ENI, IMDSv2 settings, and encrypted 40-GiB gp3 root volume).
- Local review: operator CreateStack now requires the `cloudformation:ResourceTypes` key to exist as well as matching the approved allowlist. MFA denial covers session start/resume/terminate; SSM start is constrained to the project-tagged instance and exact port-forward document with the document access check enabled.
- Local review: CloudFormation rollback allows only tagged project resources; no stack deletion, instance termination-protection change, or EBS volume deletion was added. KeyPair rollback's Parameter Store permission is restricted to the EC2 key-pair parameter path.
- Validation evidence from this turn is repository-local JSON/structure checks and documentation review only. No AWS API, Access Analyzer, IAM simulation, image build, GHCR publish, or provisioning command was run. There are no live AWS screenshots to capture at this preparation stage.
- IAM review package: `hd-devops-iam-review.zip` contains only the three IAM policy drafts and `docs/aws-k3s.md` validation/upload instructions. Local SHA-256: `712723DD169F59CE727747F60F20E285DBAEC76B0784CF8C223B99AD14D85F2A`; 17,662 bytes. Contents were listed and checked; no credentials or generated secrets are included. Upload to CloudShell has not been performed.

## 2026-12-18 CloudFormation template correction

- Owner-reported CloudFormation `ValidateTemplate` failure: an unquoted comma-separated security-group egress description in a YAML flow mapping was parsed as extra null entries. Owner also reported that `DescribeStacks` confirmed no `hd-devops-k3s` stack exists.
- Corrected the description quoting, moved launch-template resource tags out of `LaunchTemplateData` to the `AWS::EC2::LaunchTemplate.Properties` level, and removed the unnecessary `Fn::Sub` wrapper so the shell's `$HELM_VERSION` is not treated as a CloudFormation substitution variable.
- `cfn-lint` 1.64.0 full-template validation: **PASS**, zero findings. `git diff --check`: **PASS**.
- No AWS API calls or provisioning were performed from this workstation. No image builds, IAM checks, or new screenshots were needed for this template-only correction.
- Corrected `aws/k3s/stack.yaml` SHA-256: `59144882296AA8ACBA1AB6A8EF335ACE8AAD9E49A590FC82208AC1FBD45A083E`.
