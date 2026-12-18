# Task 2.3 AWS K3s evidence register

Status: **deployment and recovery facts below are owner-reported**; workstation did not use AWS credentials or APIs, and changed no AWS resources. This folder retains preparation evidence plus sanitized status supplied by the owner. The earlier screenshot directory and review ZIP were not modified. A separate sanitized public homepage baseline is at `evidence/phase-4/before.png`. Do not treat owner-reported facts as independently verified AWS API checks.

## Prepared artifacts

- `aws/k3s/stack.yaml`: tagged isolated single-node VPC/EC2 K3s CloudFormation template, encrypted gp3 volume, public web ingress ports only, and an ephemeral keypair usable only through SSM port forwarding.
- `aws/iam/`: account-ID-placeholder drafts for scoped CloudFormation execution, trust and operator permissions.
- `aws/iam/hd-devops-k3s-node-trust-policy.json`: EC2-only trust document for the administrator-created node role.
- `aws/iam/hd-devops-k3s-node-trust-policy.json`: EC2-only trust document for the administrator-created node role.
- `scripts/aws/preflight-k3s.sh`: read-only CloudShell capacity-offering, type, AMI and quota check.
- `scripts/aws/provision-k3s.sh`: approval-gated provisioning script; not executed.
- `scripts/aws/Publish-Images-GHCR.ps1`: initial local image publication preparation. Ten images at the immutable `sha-f241c85403c33feb6a5c759afb24803106c6dcd5` tag are owner-reported published; package visibility is not independently verified by this workstation. Future automated publishing is pending Task 2.4.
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

## CloudFormation IAM capability/resource-type resolution

- Owner reported `ValidateTemplate` passed for commit `20adb64`, followed by the requirement for `CAPABILITY_NAMED_IAM` conflicting with the restricted `--resource-types` allowlist.
- Removed the EC2 SSM node role and instance profile from the stack. `NodeLaunchTemplate` now references the fixed pre-existing `hd-devops-k3s-node-profile` name.
- Added a trust-policy draft and administrator-only CloudShell commands to create the dedicated EC2 role/profile and attach only `AmazonSSMManagedInstanceCore`. The CloudFormation execution policy no longer creates, attaches, reads or deletes the node role/profile; its exact `iam:PassRole` to the node role for `ec2.amazonaws.com` remains.
- Removed `AWS::IAM::Role` and `AWS::IAM::InstanceProfile` from the strict operator `cloudformation:ResourceTypes` allowlist while retaining `Null:false`, the full set of stack EC2 resource types, MFA enforcement and the named CloudFormation role PassRole restriction. Removed `CAPABILITY_NAMED_IAM` from the create-stack command.
- Local checks: `cfn-lint` 1.64.0 full template **PASS** (zero findings); `bash -n scripts/aws/provision-k3s.sh` **PASS**; policy JSON and targeted ResourceTypes/MFA/PassRole assertions **PASS**; `git diff --check` **PASS**.
- No administrator IAM command, Access Analyzer, AWS simulation, CloudFormation API, or resource provisioning was performed. No image builds or screenshots were needed for this local manifest/policy correction.

## Resolve CloudFormation IAM capability conflict

- Owner reported `ValidateTemplate` passed for commit `20adb64`, but stack creation required `CAPABILITY_NAMED_IAM` while the strict CloudFormation `ResourceTypes` list was also supplied.
- Removed IAM role/profile resources from the template. It now references the administrator-created `hd-devops-k3s-node-profile`; the new node-role trust document permits only EC2 to assume the role, and administrator-only commands attach only `AmazonSSMManagedInstanceCore`.
- Removed node-role/profile create, attach, read and delete actions from the CloudFormation execution policy; retained `iam:PassRole` only for the named node role and EC2 service. Removed IAM resource types from the operator allowlist and `CAPABILITY_NAMED_IAM` from the provisioning command. MFA enforcement and the `Null:false` resource-type guard remain.
- Local checks passed: `cfn-lint` 1.64.0 on the full template (zero findings), Bash syntax for the provisioning script, IAM JSON parsing, exact equality of template/operator/script resource-type allowlists, and targeted MFA/PassRole assertions.
- No IAM or CloudFormation API actions, simulations, role/profile creation, deployment, image builds or screenshots were performed.
- Review package: `hd-devops-cfn-profile-separation.zip` (23,379 bytes) contains the updated CloudFormation template, provisioning script, four IAM JSON documents and `docs/aws-k3s.md`. SHA-256: `2AD4B4C03F672FF80F4E3A3B60D2EA1E979C9ACF077078538F56DB0200C43968`. Entries were inspected; this archive contains no generated credentials or environment files.

## 2026-12-18 live AWS deployment update (owner-reported)

- CloudFormation stack `hd-devops-k3s`: `UPDATE_COMPLETE`.
- Ubuntu 24.04.5 LTS; K3s `v1.34.11+k3s1`; node `Ready`; system workloads healthy; Helm `v4.3.3`.
- SSM port-forward tunnel verified. SSH recovery completed, and the old public key was retired from the running node. Password authentication and root SSH login are disabled.
- The historical cloud-init error was investigated. The final SSH configuration passed validation and its reload completed successfully. Template logic now tests `sshd -t` before active SSH service reload and tolerates Ubuntu's active socket-activation path.
- Current evaluation recovery key paths are `$HOME/.ssh/hd-devops-k3s-cloudshell` and `.pub` in CloudShell. Key material was not copied into this repository or evidence.
- These node and recovery results are supplied by the owner, not independently queried from AWS on this workstation. Public homepage, admin login, mobile web and readiness returned HTTPS 200 during a separate external GET check. The readiness response reported DB and HAPI healthy and RLS enforced with bypass disabled.
- HTTP GET and method-preserving POST redirects were observed to advertise port 8443 rather than 443. A chart correction is prepared but has not been deployed. This is a live routing FAIL until the reviewed workflow can deploy and verify the fix.
- No authenticated patient/staff journey, app-data persistence, rollback result or current AWS billing balance is asserted. Current credits/spend remain blocked on CloudShell access.
- The previous untracked review ZIP and screenshot directory were preserved. The new screenshot is separate under `evidence/phase-4/` and contains only the public unauthenticated homepage.

## 2026-12-19 read-only public endpoint verification

- From the workstation, `curl.exe --max-time 20 -sS -o NUL -w '%{http_code} %{url_effective} %{redirect_url}'` returned **200** for the public web homepage, admin login page, mobile web homepage and `/v1/health/ready` over HTTPS. TLS verification succeeded for all four URLs.
- The HTTP homepage returned **301** to `https://13-229-235-189.sslip.io:8443/`. This confirms the live redirect defect remains unresolved; port 8443 is not the expected public HTTPS port 443.
- The checks were unauthenticated GET requests only. The readiness response body, patient/staff data, application credentials and AWS APIs were not accessed. No AWS resource was changed. The earlier stack/node/SSH facts remain owner-reported; HTTPS endpoint reachability is independently rechecked, but authenticated application behavior, current node capacity, workload details and billing are not verified here.

## 2026-12-18 deployment-fix synchronization: local evidence

- Provision script uses approved AWS CLI tag syntax, `--disable-rollback`, exact pinned Ubuntu AMI parameter, and retains approval/termination-protection gates.
- IAM drafts replace key pair creation with import, allow tagged subnet/security-group/route-table operations within the tagged VPC, pin the verified AMI ARN, and use `BoolIfExists` for the two SSM document-access checks. MFA, resource scoping and existing rollback restrictions are retained.
- CloudFormation SSH bootstrap validates `sshd` configuration before service reload and safely handles active socket activation.
- Validation executed locally: Bash syntax for provisioning and extracted UserData shell, JSON parsing, targeted policy/template assertions, and `git diff --check`. cfn-lint 1.64.0 was installed into an isolated temporary virtual environment and passed against the full current template (zero findings). No AWS IAM simulation/API call was run from this workstation.
