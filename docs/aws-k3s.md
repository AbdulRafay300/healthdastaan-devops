# AWS K3s deployment preparation

This guide prepares one isolated, single-node Ubuntu 24.04 amd64 K3s host in `ap-southeast-1`. It is an optional public evaluation environment, not highly available production infrastructure. **No AWS resources have been provisioned by this change.** The local AWS CLI login previously returned `TokenExpired`; that login must not be retried. Run the documented read-only preflight and, only after explicit owner approval, provisioning from AWS CloudShell.

## Prerequisites and gates

- PR #2 was merged to `development`; this work is on `feature/aws-deployment` based on merge commit `33dd913`.
- Use only the restricted `hd-devops` identity in CloudShell. The checked-in IAM JSON files are policy drafts for an account administrator to review and attach. The CloudFormation service role is required because the operator should only create the named stack. Validate policies with IAM Access Analyzer and review the exact template/resource-type list before approval; this repository cannot verify account-specific permissions.
- The account administrator must substitute the account ID in angle-bracket placeholders in the IAM drafts, authorize the exact named resources and create the `hd-devops-k3s-cfn-exec` role using `aws/iam/hd-devops-cfn-exec-trust-policy.json`. Restrict the operator to pass only this role. No policy should grant access to unrelated FYP resources. No access keys, MFA codes, session tokens, database values or application credentials belong in this repository.
- **Free hostname option:** use sslip.io (or its nip.io service), which resolves a hostname containing the public IP without registering a domain or adding DNS records. After the instance exists, in CloudShell set `IP=$(aws cloudformation describe-stacks --region ap-southeast-1 --stack-name hd-devops-k3s --query "Stacks[0].Outputs[?OutputKey=='PublicIp'].OutputValue | [0]" --output text)` and `HD_DEVOPS_DOMAIN="${IP//./-}.sslip.io"`; for example, `203.0.113.10` becomes `203-0-113-10.sslip.io`. The chart derives `admin.` and `mobile.` SANs automatically. Confirm all three names resolve to the node with `getent ahostsv4 "$HD_DEVOPS_DOMAIN"`, `getent ahostsv4 "admin.$HD_DEVOPS_DOMAIN"`, and `getent ahostsv4 "mobile.$HD_DEVOPS_DOMAIN"`. No manual DNS or certificate upload is needed; cert-manager requests one Let's Encrypt HTTP-01 SAN certificate. Supply a real certificate-contact email. This third-party free DNS service is a convenience, has no SLA, and hostname changes if the public IP changes. For a custom domain instead, manually create A records for apex/admin/mobile and remove unusable AAAA records before deployment.
- A successful registry publish is not yet available. The existing local verified image set has not been published to GHCR. After an approved clean commit, `scripts/aws/Publish-Images-GHCR.ps1` reuses eight existing images and builds only admin and Flutter web with the required public HTTPS API origin. Keep all ten packages private; use immutable `sha-<40 lowercase commit hex>` tags. A short-lived least-privilege `read:packages` token is needed on the node deployment step.
- The Helm chart keeps namespace ingress default-denied while allowing only Traefik to reach application ports and the ephemeral cert-manager HTTP-01 solver port. cert-manager requires an explicit ingress-controller-to-solver allowance when a namespace has default-deny policies ([cert-manager HTTP-01 network policy guidance](https://cert-manager.io/docs/configuration/acme/http01/)).
- Review source and licensing for any public release separately. This task does not change repository visibility.

## Instance and credit assessment

Target: one `m7i-flex.large` (2 vCPU, 8 GiB), Ubuntu 24.04 amd64, encrypted 40 GiB gp3 root disk, one public IPv4. This instance type/AZ offering check does not prove spare capacity. Actual placement can fail with `InsufficientInstanceCapacity`; no read-only API can guarantee On-Demand capacity. Do not create a Capacity Reservation for this MVP.

Indicative Singapore list-price math for 730 hours, checked against current public price references on 2026-12-17:

| Item | Estimate |
|---|---:|
| `m7i-flex.large`, $0.1197/hour | $87.38/month |
| 40 GiB gp3, $0.192/GiB-month | $7.68/month |
| Public IPv4, $0.005/hour | $3.65/month |
| **Base total** | **$98.71/month** |
| Planning allowance for later basic monitoring | +$10/month (estimate only) |
| Base plus allowance | $108.71/month |
| User-reported remaining credits | $115.02 |

For a seven-day (168-hour) run, the same rates estimate **$22.72** base: EC2 $20.11 + gp3 $1.77 + public IPv4 $0.84. Including the illustrative $10/month basic-monitoring allowance prorated to seven days adds $2.30, for **$25.02**. A two-hour same-size rolling-update overlap adds about $0.27. Monitoring is deferred and this allowance is not a quote. Excludes outbound transfer, taxes, snapshots, retained storage, and unrelated account usage.

The base estimate uses about 85.8% of reported credits per 30-day-equivalent month and leaves $16.31 before network egress, tax, DNS/domain charges, snapshots, retained disks or other account usage. With the illustrative $10 monitoring allowance, $6.31 remains. Two additional hours with a second same-size instance, 40-GiB disk and public IPv4 for a future rolling-update exercise are about $0.27. A second persistent node for one month would add roughly another $98.71. This single-node plan therefore cannot sustain a month-long two-node overlap from these credits. Monitoring is not part of this task and the allowance is not an AWS quote.

Pricing may change and discounts, taxes, credit eligibility and existing account charges vary. Before approval, confirm current regional prices with the AWS Pricing Calculator/API and inspect actual credits and billing in the account. The [EC2 M7i family](https://aws.amazon.com/ec2/instance-types/m7i/), [VPC public IPv4 pricing](https://aws.amazon.com/vpc/pricing/), [EBS pricing](https://aws.amazon.com/ebs/pricing/) and the account billing page are the references. User-provided free-plan eligibility and credit balance are not independently verified here. Stop the stack when it is not being evaluated.

Resource budget: the K3s profile requests approximately 0.875 vCPU and 2.625 GiB for five two-replica stateless Deployments plus Postgres, MinIO and FHIR, then 0.125 vCPU and 0.313 GiB for the two initialization Jobs: about 1 vCPU and 2.94 GiB total before system pods. A simultaneous maximum rolling surge across all five Deployments adds about 0.3 vCPU and 0.875 GiB of requests. Configured application/job memory limits sum to about 6.7 GiB before surge; Traefik, cert-manager, K3s, OS and image cache consume additional resources. These values leave constrained peak headroom on an 8-GiB node, so verify schedulability, node allocatable memory and current usage before a no-unavailable rollout. Replicas share one host and do not provide node-level HA. The disk has limited headroom; monitor manually and retain recoverable backups before recovery exercises.

## Read-only CloudShell preflight

1. Review `aws/iam/hd-devops-operator-policy.json`, `aws/iam/hd-devops-cfn-execution-policy.json` and `aws/iam/hd-devops-cfn-exec-trust-policy.json` with the account administrator. They are scoped starting drafts, not proven policies; IAM action/resource/condition support and CloudFormation rollback permissions must be checked against the actual account. Restrict the execution role trust to CloudFormation and the approved account. Require MFA at identity-policy level for the human principal. In CloudShell, after uploading this reviewed branch and obtaining the account ID from the authorized administrator (do not publish it), validate draft syntax with:

   ```bash
   cd ~/environment/healthdastaan-devops
   ACCOUNT_ID="$(aws sts get-caller-identity --query Account --output text)"
   sed "s/<ACCOUNT_ID>/$ACCOUNT_ID/g" aws/iam/hd-devops-operator-policy.json > /tmp/hd-devops-operator-policy.json
   sed "s/<ACCOUNT_ID>/$ACCOUNT_ID/g" aws/iam/hd-devops-cfn-execution-policy.json > /tmp/hd-devops-cfn-execution-policy.json
   sed "s/<ACCOUNT_ID>/$ACCOUNT_ID/g" aws/iam/hd-devops-cfn-exec-trust-policy.json > /tmp/hd-devops-cfn-exec-trust-policy.json
   aws accessanalyzer validate-policy --policy-type IDENTITY_POLICY --policy-document file:///tmp/hd-devops-operator-policy.json --region ap-southeast-1
   aws accessanalyzer validate-policy --policy-type IDENTITY_POLICY --policy-document file:///tmp/hd-devops-cfn-execution-policy.json --region ap-southeast-1
   aws accessanalyzer validate-policy --policy-type RESOURCE_POLICY --validate-policy-resource-type AWS::IAM::AssumeRolePolicyDocument --policy-document file:///tmp/hd-devops-cfn-exec-trust-policy.json --region ap-southeast-1
   ```

   Share the validation findings privately with the admin. Replace any `FATAL` findings and resolve warnings by reviewing the underlying actions/conditions; validation is not an authorization grant or proof that CloudFormation rollback works. Admin approval is still required to attach the operator policy and create the named execution role/trust/policy. Keep the generated `/tmp` copies private and remove them at the end of the CloudShell session.
2. In CloudShell, upload the reviewed repository archive or clone the approved feature branch, then run the exact read-only preflight commands:

   ```bash
   export AWS_REGION=ap-southeast-1
   export AWS_DEFAULT_REGION=ap-southeast-1
   cd ~/environment/healthdastaan-devops
   bash scripts/aws/preflight-k3s.sh
   ```

3. The script only checks identity, type specs, AZ offerings, canonical Ubuntu AMI parameter and (when permitted) the regional vCPU quota limit. It does not inspect current account-wide vCPU usage, because that would require broader EC2 inventory access; have the account administrator confirm at least 2 available vCPU before approval. It never starts an instance, reserves capacity, or changes configuration. An AZ offering is not live capacity. Save only sanitized output. Do not include caller identity/account IDs in public screenshots.

## Provisioning (approval required)

Do not run until the owner explicitly approves spending the estimated credits and the account administrator has approved the template and execution role. From CloudShell:

```bash
export AWS_REGION=ap-southeast-1
export AWS_DEFAULT_REGION=ap-southeast-1
export HD_DEVOPS_CFN_ROLE_ARN='arn:aws:iam::<account-id>:role/hd-devops-k3s-cfn-exec'
export HD_DEVOPS_AWS_APPROVED=CREATE
bash scripts/aws/provision-k3s.sh
```

The script validates the template, requires a second exact `CREATE hd-devops-k3s` confirmation, and refuses to update/adopt an existing stack. It creates a tagged dedicated VPC/subnet/route, SG with only public TCP 80/443, one EC2 instance, encrypted gp3 disk, and an SSM-only node role. SSH port 22 remains closed to the network. An ephemeral Ed25519 keypair is generated inside CloudShell; CloudFormation receives only its public half. The private key stays mode 0600 in CloudShell and supports package transfer over an SSM port-forwarded SSH connection as Ubuntu (root login and password authentication are disabled). IMDSv2 is required, K3s secrets encryption is enabled, and CloudFormation/instance termination protection are set in the initial stack create request. A failed creation is left for explicit inspection (`DO_NOTHING`); do not run a broad cleanup. The host installs checksum-pinned K3s and Helm v4.3.3, verifying both SHA-256 values before use. The Helm version was checked against the installed local client. Do not run the script with a production FYP identity or data. The account administrator should review the template and resource-type allowlist before owner approval.

Run deployment only after provisioning approval and successful SSM/K3s readiness:

1. In an approved clean local checkout, review the source commit and run the GHCR image publication script interactively. Keep packages private. The script will build admin/Flutter images because their existing Kind builds embed localhost URLs; other images are reused.
2. Create an archive containing `charts/healthdastaan/`, `k8s/namespace.yaml`, `scripts/aws/deploy-k3s.sh` and `scripts/aws/verify-k3s.sh`, preserving their repository-relative paths. Upload this archive through the CloudShell console file upload. In CloudShell tab 1, start the SSM tunnel (fill in the instance ID from the stack output):

   ```bash
   aws ssm start-session --target i-REPLACE_WITH_HD_DEVOPS_INSTANCE --document-name AWS-StartPortForwardingSession --parameters '{"portNumber":["22"],"localPortNumber":["2222"]}'
   ```

   In tab 2, copy the package through the local tunnel using the generated CloudShell key, then connect as `ubuntu` and extract it under `/opt/hd-devops`:

   ```bash
   scp -P 2222 -i "$HOME/.ssh/hd-devops-k3s-cloudshell" -o StrictHostKeyChecking=accept-new "$HOME/hd-devops-package.zip" ubuntu@localhost:/tmp/hd-devops-package.zip
   ssh -p 2222 -i "$HOME/.ssh/hd-devops-k3s-cloudshell" -o StrictHostKeyChecking=accept-new ubuntu@localhost
   ```

   On the node, extract the archive preserving the listed paths, then deploy with the real controlled values:

   ```bash
   sudo install -d -m 0755 /opt/hd-devops
   sudo unzip -q /tmp/hd-devops-package.zip -d /opt/hd-devops
   sudo env HD_DEVOPS_DOMAIN=your-domain.example HD_DEVOPS_CONTACT_EMAIL=you@example.org HD_DEVOPS_IMAGE_TAG=sha-<full-commit-sha> /opt/hd-devops/scripts/aws/deploy-k3s.sh
   ```

   Port 22 stays unreachable except through the authenticated SSM tunnel.
3. This creates random independent synthetic/demo secrets only under `/root/.config/hd-devops-secrets` with owner-only permissions, prompts for a hidden GHCR read token, stores the image pull secret in Kubernetes, installs cert-manager and deploys the chart. It does not print credential values. The app routes are reachable over HTTP briefly while ACME HTTP-01 certificates are issued; the script only installs the HTTP-to-HTTPS redirect after all certificates are ready. Do not sign in or send any application data until the script finishes successfully and HTTP redirects are verified. Use synthetic records only. Demo emails are listed in [the local Docker guide](../docker/README.md). If needed, retrieve one password at a time in the authenticated interactive SSH session with `sudo cat /root/.config/hd-devops-secrets/demo_patient` (or the matching `demo_staff`, `demo_admin`, etc. filename); do not redirect, pipe, paste into a command, terminal recording or screenshot. Close the session and clear terminal scrollback after the demonstration.
4. Run `sudo env HD_DEVOPS_DOMAIN=your-domain.example /opt/hd-devops/scripts/aws/verify-k3s.sh`. Inspect the output before sharing. It captures node/workload/service/ingress/PVC/security summaries and HTTP status codes without reading Secret resources.
5. From a private browser session, verify patient sign-in and one synthetic record/document journey, staff sign-in and the admin challenge. Record the admin MFA check as incomplete until its factor is fully exercised; do not represent AI inference as working (known HTTP 501). For storage/database persistence, confirm all three PVCs are Bound, perform one synthetic document upload/read, then restart the MinIO and PostgreSQL StatefulSet pods one at a time with `kubectl rollout restart statefulset/hd-devops-minio -n hd-devops` and `kubectl rollout restart statefulset/hd-devops-postgres -n hd-devops`; wait for each rollout and confirm the same synthetic object/record remains. This recovery exercise causes brief single-node service interruptions and should be scheduled after the initial public smoke check.

## Recovery and teardown

Use `kubectl rollout undo deployment/hd-devops-<workload> -n hd-devops` only for a compatible previous immutable image tag and after confirming migration compatibility. StatefulSet PVCs are retained by Helm resource policy; a stack teardown must not be treated as data deletion. The current bootstrap stack intentionally sets EBS `DeleteOnTermination: false`, so deleting the stack leaves a tagged encrypted root volume that continues to incur charges. Record its volume ID, snapshot only if separately approved, and remove it manually only after confirming the data is disposable and owner approval is explicit.

For cost monitoring, use the Billing console's Cost Explorer filtered to `ap-southeast-1`, EC2, EBS and public IPv4, and inspect the Credits balance. Create a monthly cost budget with email alerts at $25 and $30 (or lower thresholds agreed by the owner); basic AWS Budgets alerts have no charge. Do not add action-enabled budgets or paid monitoring for this task. AWS says basic budget monitoring/alerts are free; first two action-enabled budgets are also free, then $0.10/day each ([AWS Budgets pricing](https://aws.amazon.com/aws-cost-management/aws-budgets/pricing/)). Billing data and alerts can lag, so do not treat them as a real-time spend cap.

To pause after deployment while retaining data, retrieve only this stack's instance ID and stop that instance:

```bash
INSTANCE_ID="$(aws cloudformation describe-stacks --region ap-southeast-1 --stack-name hd-devops-k3s --query "Stacks[0].Outputs[?OutputKey=='InstanceId'].OutputValue | [0]" --output text)"
aws ec2 stop-instances --region ap-southeast-1 --instance-ids "$INSTANCE_ID"
aws ec2 wait instance-stopped --region ap-southeast-1 --instance-ids "$INSTANCE_ID"
```

This stops compute billing but EBS remains billable; public IPv4 is released/changes and public URLs stop working. Resume only when needed:

```bash
aws ec2 start-instances --region ap-southeast-1 --instance-ids "$INSTANCE_ID"
aws ec2 wait instance-running --region ap-southeast-1 --instance-ids "$INSTANCE_ID"
aws ec2 wait instance-status-ok --region ap-southeast-1 --instance-ids "$INSTANCE_ID"
```

Then wait for SSM/K3s readiness, recalculate the sslip.io hostname from the new public IPv4, update Helm ingress/certificate values and reverify TLS. These lifecycle commands are for the tagged stack instance only. Full teardown is a separate owner-approved destructive action; termination protection must be disabled deliberately and the retained EBS volume must be handled explicitly.

Termination protection must be deliberately disabled before deleting the CloudFormation stack. Use the reviewed operator/administrator path to disable instance and stack protection, confirm the exact stack name `hd-devops-k3s` and `Project=hd-devops` tags, then delete only that stack. Verify the retained volume, snapshots, public IPv4, EIP allocations, ENIs and VPC resources afterward. Do not use broad cleanup, wildcard resource deletion, or Docker/Kubernetes cleanup commands against unrelated infrastructure. Preserve synthetic data/evidence until the evaluator signs off.

## Evidence status and limits

`evidence/task-2.3/aws/README.md` tracks this preparation. This branch contains no AWS deployment screenshots or live verification logs because AWS authentication is unavailable locally and CloudShell has not been used here. After an approved deployment, capture only the node, ready workloads, services, ingress, bound PVCs, and browser application screens; redact account IDs, domains if private, tokens, session identifiers and any secret values. Do not claim public URL, auth, data persistence, pod recovery or rollback success until the corresponding live checks have run.

Known application limits from Task 2.3 remain: AI inference endpoint returns HTTP 501, admin MFA is not fully verified, and seven moderate dependency advisories were recorded. Automated GHCR publishing is pending Task 2.4. No CI/CD, monitoring or AWS provisioning is included in this preparation.
