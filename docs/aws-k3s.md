# AWS K3s evaluation deployment and operations

This guide documents one isolated, single-node Ubuntu 24.04 amd64 K3s evaluation host in `ap-southeast-1`; it is not highly available production infrastructure. The owner reports the current CloudFormation stack is `UPDATE_COMPLETE`, with a Ready K3s node and healthy system workloads (details below). The deployed application endpoints were externally checked over HTTPS and returned HTTP 200. This workstation makes no AWS API calls; the local AWS CLI session previously returned `TokenExpired` and must not be retried. Any new AWS provisioning or account-side changes remain approval-gated.

### Current evaluation deployment (owner-reported, 2026-12-18)

- CloudFormation stack `hd-devops-k3s`: `UPDATE_COMPLETE`.
- Instance OS: Ubuntu 24.04.5 LTS. K3s: `v1.34.11+k3s1`; node is `Ready`, and system workloads are healthy. Helm: `v4.3.3`.
- SSM port-forward tunnel was verified. SSH recovery was completed; the old public key was retired from the running node. Password authentication and root SSH login are disabled.
- A historical cloud-init error was investigated. The final SSH configuration was validated and the SSH reload completed successfully. The stack now validates `/usr/sbin/sshd -t` before reloading an active `ssh.service`; with Ubuntu socket activation, an active `ssh.socket` is accepted and starts sshd on demand.
- Recovery key path in the current evaluation CloudShell home: `$HOME/.ssh/hd-devops-k3s-cloudshell` (private) and `$HOME/.ssh/hd-devops-k3s-cloudshell.pub` (public). Do not copy either key into this repository or evidence. These are owner-reported facts; no AWS API was called from this workstation.
- Public evaluation URLs supplied by the owner: `https://13-229-235-189.sslip.io/`, `https://admin.13-229-235-189.sslip.io/login`, `https://mobile.13-229-235-189.sslip.io/`, and `https://13-229-235-189.sslip.io/v1/health/ready`. A prior workstation GET check returned 200 from each page and the readiness endpoint. HTTP redirects were also checked: GET/POST responses point to public HTTPS port `8443` instead of `443`. The chart fix is prepared in the feature branch; it is not deployed. No authenticated patient/staff journey or current AWS billing check is claimed.
- Ten private GHCR SHA-tagged images at `sha-f241c85403c33feb6a5c759afb24803106c6dcd5` are owner-reported as published. The registry package API was not available to the workstation token. Automated GHCR publication and rollout are not yet active.
- The `UPDATE_COMPLETE` status indicates a stack update, not a claim that public application ingress or every application endpoint was verified. Record those checks separately when supplied; do not infer them from node/system readiness.

## Prerequisites and gates

- PR #2 was merged to `development`; this work is on `feature/aws-deployment` based on merge commit `33dd913`.
- Use only the restricted `hd-devops` identity for deployment after setup. The checked-in IAM JSON files are policy drafts for an account administrator to review and attach. The CloudFormation service role is required because the operator should only create the named stack. The EC2 SSM node role and instance profile must be created separately by an account administrator before stack creation; this stack references the exact existing instance-profile name and contains no IAM resources. Validate policies with IAM Access Analyzer and review the exact template/resource-type list before approval; this repository cannot verify account-specific permissions.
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

3. Owner-reported CloudShell preflight result: Singapore, `m7i-flex.large` offered, Ubuntu AMI resolved, 5-vCPU On-Demand quota, zero running/pending instances at check time, $115.02 credits, and the narrow `HDDevOpsAmiReadOnly` permission added. This is recorded as manually supplied evidence, not independently verified here. An AZ offering is not live capacity and the credit balance may change. The script checks identity, specs, AZ offerings, AMI parameter and quota limit; it does not query current account-wide usage. Avoid repeating it unless values have changed before creation. Never include caller identity/account IDs in shared evidence.

## Pinned Canonical AMI and refresh procedure

The current evaluation is pinned to verified Canonical Ubuntu 24.04.5 LTS AMI `ami-0a62fb279d5f0d05e`. The template allows only that ID, the provision script passes it explicitly and stops if the template default/allowlist differs, and the CloudFormation execution policy authorizes only that AMI ARN for `RunInstances`. Do not pass an arbitrary `UbuntuAmiId` or replace this with a latest-AMI lookup during provisioning.

For a future image refresh, do this review before any replacement stack or node is approved. In an administrator-approved CloudShell session, resolve the Canonical public SSM parameter and verify image metadata:

```bash
export AWS_REGION=ap-southeast-1 AWS_DEFAULT_REGION=ap-southeast-1
CANDIDATE_AMI_ID="$(aws ssm get-parameter --name /aws/service/canonical/ubuntu/server/24.04/stable/current/amd64/hvm/ebs-gp3/ami-id --query 'Parameter.Value' --output text)"
aws ec2 describe-images --region ap-southeast-1 --image-ids "$CANDIDATE_AMI_ID" --query 'Images[].{ImageId:ImageId,OwnerId:OwnerId,Name:Name,Architecture:Architecture,State:State}' --output table
```

Require owner ID `099720109477`, x86_64 architecture, available state and the intended Ubuntu 24.04 release. After owner approval, update the same literal AMI ID in the template `Default` and `AllowedValues`, `UBUNTU_AMI_ID` in `scripts/aws/provision-k3s.sh`, and the exact image ARN in `RunInstancesOnlyFromCanonicalUbuntuImages`. Update the AMI simulator input and this evidence, then run full `cfn-lint`, Access Analyzer validation and positive exact-ID/negative different-ID simulations. An administrator must approve and apply the new operator/execution policy versions before any newly authorized deployment. Keep the current evaluation node unchanged unless a separate replacement/update approval is granted.

## Administrator IAM validation, simulation and attachment

The account administrator should run this section in CloudShell from the reviewed `feature/aws-deployment` checkout. Verify the intended DevOps account, retain MFA, and keep the account ID private. The operator `ResourceTypes` allowlist and execution-role IAM permissions were revised after earlier simulations, so re-run the affected checks below against the current package. Reuse completed `RunInstances` simulations for unchanged resource types/conditions, but rerun the exact pinned AMI positive/negative cases because AMI authorization changed. Also run the added VPC-scoped network-create and ImportKeyPair simulations below. No provisioning is part of this validation section. Do not overwrite or remove the existing `HDDevOpsAmiReadOnly` permission. Review all Access Analyzer findings; simulation is not proof that CloudFormation will succeed ([AWS validation guidance](https://docs.aws.amazon.com/IAM/latest/UserGuide/access-analyzer-policy-validation.html), [simulator limitations](https://docs.aws.amazon.com/IAM/latest/UserGuide/access_policies_testing-policies.html)).

### Package and upload the deployment review files

From Windows PowerShell 5.1, create the small review ZIP containing the updated template, provisioning script, all four IAM JSON documents, and this deployment guide:

```powershell
$Repo = 'C:\DevOps\healthdastaan-devops'
$Stage = Join-Path $env:TEMP ('hd-devops-cfn-profile-separation-' + [guid]::NewGuid().ToString('N'))
$Zip = Join-Path $Repo 'evidence\task-2.3\aws\hd-devops-cfn-profile-separation.zip'
New-Item -ItemType Directory -Force -Path (Join-Path $Stage 'aws\iam') | Out-Null
New-Item -ItemType Directory -Force -Path (Join-Path $Stage 'aws\k3s') | Out-Null
New-Item -ItemType Directory -Force -Path (Join-Path $Stage 'scripts\aws') | Out-Null
New-Item -ItemType Directory -Force -Path (Join-Path $Stage 'docs') | Out-Null
Copy-Item (Join-Path $Repo 'aws\iam\hd-devops-operator-policy.json') (Join-Path $Stage 'aws\iam\') -Force
Copy-Item (Join-Path $Repo 'aws\iam\hd-devops-cfn-execution-policy.json') (Join-Path $Stage 'aws\iam\') -Force
Copy-Item (Join-Path $Repo 'aws\iam\hd-devops-cfn-exec-trust-policy.json') (Join-Path $Stage 'aws\iam\') -Force
Copy-Item (Join-Path $Repo 'aws\iam\hd-devops-k3s-node-trust-policy.json') (Join-Path $Stage 'aws\iam\') -Force
Copy-Item (Join-Path $Repo 'aws\k3s\stack.yaml') (Join-Path $Stage 'aws\k3s\') -Force
Copy-Item (Join-Path $Repo 'scripts\aws\provision-k3s.sh') (Join-Path $Stage 'scripts\aws\') -Force
Copy-Item (Join-Path $Repo 'docs\aws-k3s.md') (Join-Path $Stage 'docs\') -Force
Compress-Archive -Path (Join-Path $Stage '*') -DestinationPath $Zip -Force
Get-FileHash -Algorithm SHA256 $Zip
```

In the AWS CloudShell console, choose **Actions → Upload file**, select the printed ZIP path, and upload it to the CloudShell home directory. Then extract and verify the package:

```bash
set -euo pipefail
mkdir -m 700 -p "$HOME/hd-devops-cfn-profile-separation"
unzip -q "$HOME/hd-devops-cfn-profile-separation.zip" -d "$HOME/hd-devops-cfn-profile-separation"
cd "$HOME/hd-devops-cfn-profile-separation"
find aws scripts docs -maxdepth 3 -type f -print | sort
jq -e . aws/iam/hd-devops-operator-policy.json aws/iam/hd-devops-cfn-execution-policy.json aws/iam/hd-devops-cfn-exec-trust-policy.json aws/iam/hd-devops-k3s-node-trust-policy.json >/dev/null
```

Use these extracted files as the inputs in the following procedure; keep generated account-specific copies private under `/tmp`.

### Prepare and validate the reviewed drafts

```bash
set -euo pipefail
cd "$HOME/hd-devops-cfn-profile-separation"
export AWS_REGION=ap-southeast-1 AWS_DEFAULT_REGION=ap-southeast-1
ACCOUNT_ID="$(aws sts get-caller-identity --query Account --output text)"
ROLE_ARN="arn:aws:iam::${ACCOUNT_ID}:role/hd-devops-k3s-cfn-exec"
STACK_ARN="arn:aws:cloudformation:ap-southeast-1:${ACCOUNT_ID}:stack/hd-devops-k3s/simulation"

sed "s/<ACCOUNT_ID>/${ACCOUNT_ID}/g" aws/iam/hd-devops-operator-policy.json > /tmp/hd-devops-operator-policy.json
sed "s/<ACCOUNT_ID>/${ACCOUNT_ID}/g" aws/iam/hd-devops-cfn-execution-policy.json > /tmp/hd-devops-cfn-execution-policy.json
sed "s/<ACCOUNT_ID>/${ACCOUNT_ID}/g" aws/iam/hd-devops-cfn-exec-trust-policy.json > /tmp/hd-devops-cfn-exec-trust-policy.json
jq -e . /tmp/hd-devops-operator-policy.json /tmp/hd-devops-cfn-execution-policy.json /tmp/hd-devops-cfn-exec-trust-policy.json aws/iam/hd-devops-k3s-node-trust-policy.json >/dev/null

aws accessanalyzer validate-policy --policy-type IDENTITY_POLICY --policy-document file:///tmp/hd-devops-operator-policy.json --region ap-southeast-1 > /tmp/hd-devops-operator-findings.json
aws accessanalyzer validate-policy --policy-type IDENTITY_POLICY --policy-document file:///tmp/hd-devops-cfn-execution-policy.json --region ap-southeast-1 > /tmp/hd-devops-execution-findings.json
aws accessanalyzer validate-policy --policy-type RESOURCE_POLICY --validate-policy-resource-type AWS::IAM::AssumeRolePolicyDocument --policy-document file:///tmp/hd-devops-cfn-exec-trust-policy.json --region ap-southeast-1 > /tmp/hd-devops-trust-findings.json
aws accessanalyzer validate-policy --policy-type RESOURCE_POLICY --validate-policy-resource-type AWS::IAM::AssumeRolePolicyDocument --policy-document file://aws/iam/hd-devops-k3s-node-trust-policy.json --region ap-southeast-1 > /tmp/hd-devops-node-trust-findings.json
aws cloudformation validate-template --region ap-southeast-1 --template-body "file://${PWD}/aws/k3s/stack.yaml" > /tmp/hd-devops-template-validation.json
for f in /tmp/hd-devops-operator-findings.json /tmp/hd-devops-execution-findings.json /tmp/hd-devops-trust-findings.json /tmp/hd-devops-node-trust-findings.json; do jq -r '.findings[]? | [.findingType,.issueCode,.findingDetails] | @tsv' "$f"; done
jq '{Description,Parameters}' /tmp/hd-devops-template-validation.json
```

Stop on unresolved `ERROR` or `SECURITY_WARNING`; review each warning/suggestion with the account administrator. Compare the CloudFormation resource-type list against `aws/k3s/stack.yaml` and `scripts/aws/provision-k3s.sh`. The explicit `Null: false` condition is intentional: `ForAllValues:StringEquals` alone can evaluate true when the key is absent.

### Simulate the operator and session boundaries

```bash
jq -n --arg policy "$(cat /tmp/hd-devops-operator-policy.json)" --arg stack "$STACK_ARN" --arg role "$ROLE_ARN" '{PolicyInputList:[$policy],ActionNames:["cloudformation:CreateStack","cloudformation:UpdateStack","cloudformation:DeleteStack","cloudformation:UpdateTerminationProtection"],ResourceArns:[$stack],ContextEntries:[{ContextKeyName:"aws:RequestedRegion",ContextKeyValues:["ap-southeast-1"],ContextKeyType:"string"},{ContextKeyName:"aws:MultiFactorAuthPresent",ContextKeyValues:["true"],ContextKeyType:"boolean"},{ContextKeyName:"aws:RequestTag/Project",ContextKeyValues:["hd-devops"],ContextKeyType:"string"},{ContextKeyName:"cloudformation:RoleArn",ContextKeyValues:[$role],ContextKeyType:"string"},{ContextKeyName:"cloudformation:ResourceTypes",ContextKeyValues:["AWS::EC2::VPC","AWS::EC2::Subnet","AWS::EC2::InternetGateway","AWS::EC2::VPCGatewayAttachment","AWS::EC2::RouteTable","AWS::EC2::Route","AWS::EC2::SubnetRouteTableAssociation","AWS::EC2::SecurityGroup","AWS::EC2::KeyPair","AWS::EC2::LaunchTemplate","AWS::EC2::Instance"],ContextKeyType:"stringList"}]}' > /tmp/hd-devops-operator-sim.json
aws iam simulate-custom-policy --cli-input-json file:///tmp/hd-devops-operator-sim.json --query 'EvaluationResults[].{Action:EvalActionName,Decision:EvalDecision,Missing:MissingContextValues}' --output table
jq ' .ContextEntries |= map(select(.ContextKeyName != "cloudformation:ResourceTypes"))' /tmp/hd-devops-operator-sim.json > /tmp/hd-devops-resource-types-missing-sim.json
aws iam simulate-custom-policy --cli-input-json file:///tmp/hd-devops-resource-types-missing-sim.json --query 'EvaluationResults[?EvalActionName==`cloudformation:CreateStack`].{Action:EvalActionName,Decision:EvalDecision,Missing:MissingContextValues}' --output table
jq '(.ContextEntries[] | select(.ContextKeyName == "cloudformation:ResourceTypes").ContextKeyValues) = ["AWS::EC2::VPC","AWS::IAM::Role"]' /tmp/hd-devops-operator-sim.json > /tmp/hd-devops-resource-types-extra-sim.json
aws iam simulate-custom-policy --cli-input-json file:///tmp/hd-devops-resource-types-extra-sim.json --query 'EvaluationResults[?EvalActionName==`cloudformation:CreateStack`].{Action:EvalActionName,Decision:EvalDecision}' --output table

jq -n --arg policy "$(cat /tmp/hd-devops-operator-policy.json)" --arg role "$ROLE_ARN" '{PolicyInputList:[$policy],ActionNames:["iam:PassRole"],ResourceArns:[$role],ContextEntries:[{ContextKeyName:"iam:PassedToService",ContextKeyValues:["cloudformation.amazonaws.com"],ContextKeyType:"string"},{ContextKeyName:"aws:MultiFactorAuthPresent",ContextKeyValues:["true"],ContextKeyType:"boolean"}]}' > /tmp/hd-devops-passrole-sim.json
aws iam simulate-custom-policy --cli-input-json file:///tmp/hd-devops-passrole-sim.json --query 'EvaluationResults[].{Action:EvalActionName,Decision:EvalDecision,Missing:MissingContextValues}' --output table

NODE_ROLE_ARN="arn:aws:iam::${ACCOUNT_ID}:role/hd-devops-k3s-node-role"
jq -n --arg policy "$(cat /tmp/hd-devops-cfn-execution-policy.json)" --arg node_role "$NODE_ROLE_ARN" '{PolicyInputList:[$policy],ActionNames:["iam:PassRole"],ResourceArns:[$node_role],ContextEntries:[{ContextKeyName:"iam:PassedToService",ContextKeyValues:["ec2.amazonaws.com"],ContextKeyType:"string"}]}' > /tmp/hd-devops-node-passrole-sim.json
aws iam simulate-custom-policy --cli-input-json file:///tmp/hd-devops-node-passrole-sim.json --query 'EvaluationResults[].{Action:EvalActionName,Decision:EvalDecision,Missing:MissingContextValues}' --output table
jq '(.ContextEntries[] | select(.ContextKeyName == "iam:PassedToService").ContextKeyValues) = ["lambda.amazonaws.com"]' /tmp/hd-devops-node-passrole-sim.json > /tmp/hd-devops-node-passrole-wrong-service-sim.json
aws iam simulate-custom-policy --cli-input-json file:///tmp/hd-devops-node-passrole-wrong-service-sim.json --query 'EvaluationResults[].{Action:EvalActionName,Decision:EvalDecision}' --output table

INSTANCE="arn:aws:ec2:ap-southeast-1:${ACCOUNT_ID}:instance/i-0123456789abcdef0"
DOCUMENT='arn:aws:ssm:ap-southeast-1::document/AWS-StartPortForwardingSession'
jq -n --arg policy "$(cat /tmp/hd-devops-operator-policy.json)" --arg instance "$INSTANCE" --arg document "$DOCUMENT" '{PolicyInputList:[$policy],ActionNames:["ssm:StartSession"],ResourceArns:[$instance,$document],ContextEntries:[{ContextKeyName:"aws:RequestedRegion",ContextKeyValues:["ap-southeast-1"],ContextKeyType:"string"},{ContextKeyName:"aws:MultiFactorAuthPresent",ContextKeyValues:["true"],ContextKeyType:"boolean"},{ContextKeyName:"ssm:resourceTag/Project",ContextKeyValues:["hd-devops"],ContextKeyType:"string"},{ContextKeyName:"ssm:SessionDocumentAccessCheck",ContextKeyValues:["true"],ContextKeyType:"boolean"}]}' > /tmp/hd-devops-ssm-sim.json
aws iam simulate-custom-policy --cli-input-json file:///tmp/hd-devops-ssm-sim.json --query 'EvaluationResults[].{Action:EvalActionName,Resource:EvalResourceName,Decision:EvalDecision,Missing:MissingContextValues}' --output table
jq '(.ContextEntries[] | select(.ContextKeyName == "ssm:SessionDocumentAccessCheck").ContextKeyValues) = ["false"]' /tmp/hd-devops-ssm-sim.json > /tmp/hd-devops-ssm-document-check-false-sim.json
aws iam simulate-custom-policy --cli-input-json file:///tmp/hd-devops-ssm-document-check-false-sim.json --query 'EvaluationResults[].{Action:EvalActionName,Resource:EvalResourceName,Decision:EvalDecision}' --output table
jq '.ContextEntries |= map(select(.ContextKeyName != "ssm:SessionDocumentAccessCheck"))' /tmp/hd-devops-ssm-sim.json > /tmp/hd-devops-ssm-document-check-absent-sim.json
aws iam simulate-custom-policy --cli-input-json file:///tmp/hd-devops-ssm-document-check-absent-sim.json --query 'EvaluationResults[].{Action:EvalActionName,Resource:EvalResourceName,Decision:EvalDecision,Missing:MissingContextValues}' --output table

for f in operator passrole ssm; do
  jq '(.ContextEntries[] | select(.ContextKeyName == "aws:MultiFactorAuthPresent").ContextKeyValues) = ["false"]' "/tmp/hd-devops-${f}-sim.json" > "/tmp/hd-devops-${f}-mfa-false-sim.json"
  aws iam simulate-custom-policy --cli-input-json "file:///tmp/hd-devops-${f}-mfa-false-sim.json" --query 'EvaluationResults[].{Action:EvalActionName,Decision:EvalDecision}' --output table
  jq '.ContextEntries |= map(select(.ContextKeyName != "aws:MultiFactorAuthPresent"))' "/tmp/hd-devops-${f}-sim.json" > "/tmp/hd-devops-${f}-mfa-missing-sim.json"
  aws iam simulate-custom-policy --cli-input-json "file:///tmp/hd-devops-${f}-mfa-missing-sim.json" --query 'EvaluationResults[].{Action:EvalActionName,Decision:EvalDecision}' --output table
done
```

Expected: only `CreateStack` is allowed among the four stack operations; missing or extra resource types (including `AWS::IAM::Role`) deny it. Operator PassRole is allowed only to the CloudFormation role, and execution-role PassRole is allowed only to the node role for EC2; the wrong-service simulation must not allow. The tagged instance plus exact port-forward document session is allowed with MFA. `BoolIfExists` means the SSM document access check is accepted when true or absent; explicitly false must not allow. Every MFA-false/missing case must be explicitly denied. Stop if results differ or required context is missing.

### Existing EC2 launch authorization (unchanged)

The EC2 `RunInstances` statements are unchanged by the role/profile separation. Reuse their completed simulation evidence; do not repeat these checks for this update. The commands below remain as reference if the `RunInstances` policy or template launch requirements change later. They cover the pinned Canonical Ubuntu 24.04.5 AMI `ami-0a62fb279d5f0d05e` and Canonical-owned snapshots, `m7i-flex.large`, IMDSv2, tagged launch resources, and encrypted 40-GiB gp3 root volume. Image authorization is pinned by exact ARN; the `ec2:Owner` context applies to snapshots only. Their synthetic ARNs never create resources.

```bash
EXEC_POLICY="$(cat /tmp/hd-devops-cfn-execution-policy.json)"
SIM_CONTEXT='[{"ContextKeyName":"aws:RequestedRegion","ContextKeyValues":["ap-southeast-1"],"ContextKeyType":"string"},{"ContextKeyName":"aws:RequestTag/Project","ContextKeyValues":["hd-devops"],"ContextKeyType":"string"},{"ContextKeyName":"aws:ResourceTag/Project","ContextKeyValues":["hd-devops"],"ContextKeyType":"string"},{"ContextKeyName":"ec2:Owner","ContextKeyValues":["099720109477"],"ContextKeyType":"string"},{"ContextKeyName":"ec2:InstanceType","ContextKeyValues":["m7i-flex.large"],"ContextKeyType":"string"},{"ContextKeyName":"ec2:MetadataHttpTokens","ContextKeyValues":["required"],"ContextKeyType":"string"},{"ContextKeyName":"ec2:MetadataHttpEndpoint","ContextKeyValues":["enabled"],"ContextKeyType":"string"},{"ContextKeyName":"ec2:MetadataHttpPutResponseHopLimit","ContextKeyValues":["1"],"ContextKeyType":"numeric"},{"ContextKeyName":"ec2:VolumeType","ContextKeyValues":["gp3"],"ContextKeyType":"string"},{"ContextKeyName":"ec2:Encrypted","ContextKeyValues":["true"],"ContextKeyType":"boolean"},{"ContextKeyName":"ec2:VolumeSize","ContextKeyValues":["40"],"ContextKeyType":"numeric"},{"ContextKeyName":"ec2:VolumeIops","ContextKeyValues":["3000"],"ContextKeyType":"numeric"},{"ContextKeyName":"ec2:VolumeThroughput","ContextKeyValues":["125"],"ContextKeyType":"numeric"}]'
for arn in \
  "arn:aws:ec2:ap-southeast-1::image/ami-0a62fb279d5f0d05e" \
  "arn:aws:ec2:ap-southeast-1:099720109477:snapshot/snap-0123456789abcdef0" \
  "arn:aws:ec2:ap-southeast-1:${ACCOUNT_ID}:instance/i-0123456789abcdef0" \
  "arn:aws:ec2:ap-southeast-1:${ACCOUNT_ID}:launch-template/lt-0123456789abcdef0" \
  "arn:aws:ec2:ap-southeast-1:${ACCOUNT_ID}:key-pair/hd-devops-k3s-cloudshell" \
  "arn:aws:ec2:ap-southeast-1:${ACCOUNT_ID}:subnet/subnet-0123456789abcdef0" \
  "arn:aws:ec2:ap-southeast-1:${ACCOUNT_ID}:security-group/sg-0123456789abcdef0" \
  "arn:aws:ec2:ap-southeast-1:${ACCOUNT_ID}:network-interface/eni-0123456789abcdef0" \
  "arn:aws:ec2:ap-southeast-1:${ACCOUNT_ID}:volume/vol-0123456789abcdef0"; do
  jq -n --arg policy "$EXEC_POLICY" --arg arn "$arn" --argjson context "$SIM_CONTEXT" '{PolicyInputList:[$policy],ActionNames:["ec2:RunInstances"],ResourceArns:[$arn],ContextEntries:$context}' > /tmp/hd-devops-runinstances-sim.json
  printf '\nResource: %s\n' "$arn"
  aws iam simulate-custom-policy --cli-input-json file:///tmp/hd-devops-runinstances-sim.json --query 'EvaluationResults[].{Action:EvalActionName,Resource:EvalResourceName,Decision:EvalDecision,Missing:MissingContextValues}' --output table
done
```

Each of those nine synthetic-resource simulations must return `allowed` with no missing context. Additionally change the instance type to `m7i-flex.xlarge`, the volume size to `41`, the Project tag to another value and snapshot owner to another value one at a time; the corresponding resource simulation must not allow `RunInstances`. The exact pinned AMI and a different AMI are checked in the dedicated image simulations below. IAM simulation has limits and does not establish real placement capacity or guarantee CloudFormation rollback.

The following copy-paste checks cover the instance and volume negative cases. They use the exact synthetic ARNs and context from the matching positive checks above:

```bash
INSTANCE_ARN="arn:aws:ec2:ap-southeast-1:${ACCOUNT_ID}:instance/i-0123456789abcdef0"
VOLUME_ARN="arn:aws:ec2:ap-southeast-1:${ACCOUNT_ID}:volume/vol-0123456789abcdef0"
jq -n --arg policy "$EXEC_POLICY" --arg arn "$INSTANCE_ARN" --argjson context "$SIM_CONTEXT" '([$context[] | select(.ContextKeyName != "ec2:VolumeType" and .ContextKeyName != "ec2:Encrypted" and .ContextKeyName != "ec2:VolumeSize" and .ContextKeyName != "ec2:VolumeIops" and .ContextKeyName != "ec2:VolumeThroughput")] | . as $ctx | {PolicyInputList:[$policy],ActionNames:["ec2:RunInstances"],ResourceArns:[$arn],ContextEntries:($ctx | map(if .ContextKeyName == "ec2:InstanceType" then .ContextKeyValues=["m7i-flex.xlarge"] else . end))})' > /tmp/hd-devops-runinstances-wrong-type.json
aws iam simulate-custom-policy --cli-input-json file:///tmp/hd-devops-runinstances-wrong-type.json --query 'EvaluationResults[].{Action:EvalActionName,Decision:EvalDecision,Missing:MissingContextValues}' --output table
jq -n --arg policy "$EXEC_POLICY" --arg arn "$VOLUME_ARN" --argjson context "$SIM_CONTEXT" '{PolicyInputList:[$policy],ActionNames:["ec2:RunInstances"],ResourceArns:[$arn],ContextEntries:[$context[] | select(.ContextKeyName == "aws:RequestedRegion" or .ContextKeyName == "aws:RequestTag/Project" or .ContextKeyName == "ec2:VolumeType" or .ContextKeyName == "ec2:Encrypted" or .ContextKeyName == "ec2:VolumeSize" or .ContextKeyName == "ec2:VolumeIops" or .ContextKeyName == "ec2:VolumeThroughput") | if .ContextKeyName == "ec2:VolumeSize" then .ContextKeyValues=["41"] else . end]}' > /tmp/hd-devops-runinstances-wrong-volume.json
aws iam simulate-custom-policy --cli-input-json file:///tmp/hd-devops-runinstances-wrong-volume.json --query 'EvaluationResults[].{Action:EvalActionName,Decision:EvalDecision,Missing:MissingContextValues}' --output table
```

Both negative simulations must be non-allow decisions. Also run the unauthorized AMI-ID and Project-tag negative cases below; neither may allow. Keep simulation output sanitized.
The exact image ARN changed with the AMI pin, and the execution policy now grants network-create actions against a project-tagged VPC plus `ImportKeyPair`. Re-run these affected checks against the updated execution policy. These synthetic ARNs are for IAM simulation only and do not create resources:

```bash
for image in ami-0a62fb279d5f0d05e ami-0123456789abcdef0; do
  IMAGE_ARN="arn:aws:ec2:ap-southeast-1::image/${image}"
  jq -n --arg policy "$EXEC_POLICY" --arg arn "$IMAGE_ARN" '{PolicyInputList:[$policy],ActionNames:["ec2:RunInstances"],ResourceArns:[$arn],ContextEntries:[{ContextKeyName:"aws:RequestedRegion",ContextKeyValues:["ap-southeast-1"],ContextKeyType:"string"}]}' > /tmp/hd-devops-image-sim.json
  printf 'Image %s\n' "$image"
  aws iam simulate-custom-policy --cli-input-json file:///tmp/hd-devops-image-sim.json --query 'EvaluationResults[].{Decision:EvalDecision,Missing:MissingContextValues}' --output table
done
VPC_ARN="arn:aws:ec2:ap-southeast-1:${ACCOUNT_ID}:vpc/vpc-0123456789abcdef0"
for action in ec2:CreateSubnet ec2:CreateSecurityGroup ec2:CreateRouteTable; do
  for project in hd-devops unrelated; do
    jq -n --arg policy "$EXEC_POLICY" --arg action "$action" --arg arn "$VPC_ARN" --arg project "$project" '{PolicyInputList:[$policy],ActionNames:[$action],ResourceArns:[$arn],ContextEntries:[{ContextKeyName:"aws:RequestedRegion",ContextKeyValues:["ap-southeast-1"],ContextKeyType:"string"},{ContextKeyName:"aws:ResourceTag/Project",ContextKeyValues:[$project],ContextKeyType:"string"}]}' > /tmp/hd-devops-network-create-sim.json
    printf '%s Project=%s\n' "$action" "$project"
    aws iam simulate-custom-policy --cli-input-json file:///tmp/hd-devops-network-create-sim.json --query 'EvaluationResults[].{Decision:EvalDecision,Missing:MissingContextValues}' --output table
  done
done
KEY_ARN="arn:aws:ec2:ap-southeast-1:${ACCOUNT_ID}:key-pair/hd-devops-k3s-cloudshell"
jq -n --arg policy "$EXEC_POLICY" --arg arn "$KEY_ARN" '{PolicyInputList:[$policy],ActionNames:["ec2:ImportKeyPair"],ResourceArns:[$arn],ContextEntries:[{ContextKeyName:"aws:RequestedRegion",ContextKeyValues:["ap-southeast-1"],ContextKeyType:"string"},{ContextKeyName:"aws:RequestTag/Project",ContextKeyValues:["hd-devops"],ContextKeyType:"string"}]}' > /tmp/hd-devops-import-key-sim.json
aws iam simulate-custom-policy --cli-input-json file:///tmp/hd-devops-import-key-sim.json --query 'EvaluationResults[].{Decision:EvalDecision,Missing:MissingContextValues}' --output table
```

Expect the exact AMI and all three network operations for `Project=hd-devops` to be allowed, while the different AMI and unrelated project tag are denied; ImportKeyPair is scoped to the exact key-pair name and the project-tagged request. Missing simulation context is inconclusive and must be resolved before attachment.

For copy-paste unauthorized AMI-ID and Project-tag negatives, run:

```bash
WRONG_IMAGE_ARN='arn:aws:ec2:ap-southeast-1::image/ami-0123456789abcdef0'
jq -n --arg policy "$EXEC_POLICY" --arg arn "$WRONG_IMAGE_ARN" --arg region ap-southeast-1 '{PolicyInputList:[$policy],ActionNames:["ec2:RunInstances"],ResourceArns:[$arn],ContextEntries:[{ContextKeyName:"aws:RequestedRegion",ContextKeyValues:[$region],ContextKeyType:"string"}]}' > /tmp/hd-devops-runinstances-wrong-ami.json
aws iam simulate-custom-policy --cli-input-json file:///tmp/hd-devops-runinstances-wrong-ami.json --query 'EvaluationResults[].{Action:EvalActionName,Decision:EvalDecision,Missing:MissingContextValues}' --output table
jq -n --arg policy "$EXEC_POLICY" --arg arn "$INSTANCE_ARN" --argjson context "$SIM_CONTEXT" '{PolicyInputList:[$policy],ActionNames:["ec2:RunInstances"],ResourceArns:[$arn],ContextEntries:[$context[] | select(.ContextKeyName == "aws:RequestedRegion" or .ContextKeyName == "aws:RequestTag/Project" or .ContextKeyName == "ec2:InstanceType" or .ContextKeyName == "ec2:MetadataHttpTokens" or .ContextKeyName == "ec2:MetadataHttpEndpoint" or .ContextKeyName == "ec2:MetadataHttpPutResponseHopLimit") | if .ContextKeyName == "aws:RequestTag/Project" then .ContextKeyValues=["unrelated"] else . end]}' > /tmp/hd-devops-runinstances-wrong-tag.json
aws iam simulate-custom-policy --cli-input-json file:///tmp/hd-devops-runinstances-wrong-tag.json --query 'EvaluationResults[].{Action:EvalActionName,Decision:EvalDecision,Missing:MissingContextValues}' --output table
```

Rollback permissions are intentionally limited to tagged `Project=hd-devops` infrastructure. The node role/profile are administrator-managed and not modified by CloudFormation. `ec2:TerminateInstances` is present only in the tagged-resource rollback statement so CloudFormation can unwind a failed create. There is no `ec2:DeleteVolume`, stack delete, stack update or termination-protection permission; the template retains its encrypted root EBS disk when the instance/stack is later removed, so disk charges continue until separately reviewed. CloudFormation's KeyPair rollback check uses `ssm:DeleteParameter` only under `parameter/ec2/keypair/*`; no general Parameter Store write/read access is added. The operator's MFA Deny covers CreateStack, PassRole, and SSM start/resume/terminate; SSM StartSession is restricted to the tagged instance and exact `AWS-StartPortForwardingSession` document with the document-access check required.

## Administrator-only EC2 SSM node role and instance profile

Before the deployment operator runs CloudFormation, an account administrator must create the dedicated EC2 role and instance profile separately. These commands require an administrator-approved CloudShell identity; they are not part of the `hd-devops` operator permissions and must not be run under the restricted deployment identity. The node role receives only AWS's managed `AmazonSSMManagedInstanceCore` policy. If either exact global name already exists, stop and inspect it instead of changing or adopting it.

```bash
set -euo pipefail
export AWS_REGION=ap-southeast-1 AWS_DEFAULT_REGION=ap-southeast-1
if aws iam get-role --role-name hd-devops-k3s-node-role >/dev/null 2>&1; then
  echo 'STOP: hd-devops-k3s-node-role already exists; inspect it before proceeding.' >&2
  exit 1
fi
if aws iam get-instance-profile --instance-profile-name hd-devops-k3s-node-profile >/dev/null 2>&1; then
  echo 'STOP: hd-devops-k3s-node-profile already exists; inspect it before proceeding.' >&2
  exit 1
fi
aws iam create-role \
  --role-name hd-devops-k3s-node-role \
  --description 'EC2 SSM access for the isolated hd-devops K3s evaluation node' \
  --assume-role-policy-document file://aws/iam/hd-devops-k3s-node-trust-policy.json \
  --tags Key=Project,Value=hd-devops Key=Environment,Value=evaluation
aws iam attach-role-policy \
  --role-name hd-devops-k3s-node-role \
  --policy-arn arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore
aws iam create-instance-profile \
  --instance-profile-name hd-devops-k3s-node-profile \
  --tags Key=Project,Value=hd-devops Key=Environment,Value=evaluation
aws iam add-role-to-instance-profile \
  --instance-profile-name hd-devops-k3s-node-profile \
  --role-name hd-devops-k3s-node-role
sleep 10
aws iam get-instance-profile \
  --instance-profile-name hd-devops-k3s-node-profile \
  --query 'InstanceProfile.Roles[].RoleName' --output text
aws iam list-attached-role-policies \
  --role-name hd-devops-k3s-node-role \
  --query 'AttachedPolicies[].PolicyArn' --output table
```

Confirm the profile contains only `hd-devops-k3s-node-role` and its attached permissions include `AmazonSSMManagedInstanceCore`. The CloudFormation execution policy retains only `iam:PassRole` for this exact role with `iam:PassedToService=ec2.amazonaws.com`; node-role/profile creation, attachment, read, and deletion permissions have been removed from that policy. The deployment stack has no IAM resource types, so `CAPABILITY_NAMED_IAM` is not needed.


### Update the existing operator and execution policies

After successful validation and affected simulations, use an administrator-approved session. First create and verify the node role/profile using the administrator-only commands above. Then update the already-created operator managed policy and execution-role inline policy. This preserves the operator policy attachment, previous managed-policy versions, unrelated identity policies, and other execution-role inline policies. If the managed policy has reached IAM's version limit, stop and review old versions rather than deleting any automatically. Do not attach a second copy or replace `HDDevOpsAmiReadOnly`.

```bash
OPERATOR_POLICY_ARN="arn:aws:iam::${ACCOUNT_ID}:policy/hd-devops/HDDevOpsK3sOperator"
aws iam get-policy --policy-arn "$OPERATOR_POLICY_ARN" --query 'Policy.{Arn:Arn,DefaultVersionId:DefaultVersionId}' --output table
aws iam list-attached-user-policies --user-name hd-devops --query 'AttachedPolicies[].PolicyName' --output table
aws iam get-role-policy --role-name hd-devops-k3s-cfn-exec --policy-name HDDevOpsK3sExecution --query 'PolicyName' --output text

aws iam create-policy-version \
  --policy-arn "$OPERATOR_POLICY_ARN" \
  --policy-document file:///tmp/hd-devops-operator-policy.json \
  --set-as-default
aws iam put-role-policy \
  --role-name hd-devops-k3s-cfn-exec \
  --policy-name HDDevOpsK3sExecution \
  --policy-document file:///tmp/hd-devops-cfn-execution-policy.json
```

Do not run these update commands until the administrator approves all findings and simulation decisions. The role/profile creation commands above are a separate administrator-only action.

### Verify effective operator and execution-role permissions

```bash
USER_ARN="arn:aws:iam::${ACCOUNT_ID}:user/hd-devops"
EXEC_ROLE_ARN="arn:aws:iam::${ACCOUNT_ID}:role/hd-devops-k3s-cfn-exec"
NODE_ROLE_ARN="arn:aws:iam::${ACCOUNT_ID}:role/hd-devops-k3s-node-role"
jq --arg principal "$USER_ARN" '{PolicySourceArn:$principal,ActionNames:.ActionNames,ResourceArns:.ResourceArns,ContextEntries:.ContextEntries}' /tmp/hd-devops-operator-sim.json > /tmp/hd-devops-principal-operator-sim.json
aws iam simulate-principal-policy --cli-input-json file:///tmp/hd-devops-principal-operator-sim.json --query 'EvaluationResults[].{Action:EvalActionName,Decision:EvalDecision,Missing:MissingContextValues}' --output table
jq --arg principal "$USER_ARN" '{PolicySourceArn:$principal,ActionNames:.ActionNames,ResourceArns:.ResourceArns,ContextEntries:.ContextEntries}' /tmp/hd-devops-passrole-sim.json > /tmp/hd-devops-principal-passrole-sim.json
aws iam simulate-principal-policy --cli-input-json file:///tmp/hd-devops-principal-passrole-sim.json --query 'EvaluationResults[].{Action:EvalActionName,Decision:EvalDecision,Missing:MissingContextValues}' --output table
jq --arg principal "$USER_ARN" '{PolicySourceArn:$principal,ActionNames:.ActionNames,ResourceArns:.ResourceArns,ContextEntries:.ContextEntries}' /tmp/hd-devops-ssm-sim.json > /tmp/hd-devops-principal-ssm-sim.json
aws iam simulate-principal-policy --cli-input-json file:///tmp/hd-devops-principal-ssm-sim.json --query 'EvaluationResults[].{Action:EvalActionName,Resource:EvalResourceName,Decision:EvalDecision,Missing:MissingContextValues}' --output table
for case in resource-types-missing-sim resource-types-extra-sim operator-mfa-false-sim operator-mfa-missing-sim; do
  jq --arg principal "$USER_ARN" '{PolicySourceArn:$principal,ActionNames:.ActionNames,ResourceArns:.ResourceArns,ContextEntries:.ContextEntries}' "/tmp/hd-devops-${case}.json" > "/tmp/hd-devops-principal-${case}.json"
  aws iam simulate-principal-policy --cli-input-json "file:///tmp/hd-devops-principal-${case}.json" --query 'EvaluationResults[].{Action:EvalActionName,Decision:EvalDecision,Missing:MissingContextValues}' --output table
done
jq -n --arg principal "$EXEC_ROLE_ARN" --arg node_role "$NODE_ROLE_ARN" '{PolicySourceArn:$principal,ActionNames:["iam:PassRole"],ResourceArns:[$node_role],ContextEntries:[{ContextKeyName:"iam:PassedToService",ContextKeyValues:["ec2.amazonaws.com"],ContextKeyType:"string"}]}' > /tmp/hd-devops-principal-node-passrole-sim.json
aws iam simulate-principal-policy --cli-input-json file:///tmp/hd-devops-principal-node-passrole-sim.json --query 'EvaluationResults[].{Action:EvalActionName,Decision:EvalDecision,Missing:MissingContextValues}' --output table
jq --arg principal "$EXEC_ROLE_ARN" '{PolicySourceArn:$principal,ActionNames:.ActionNames,ResourceArns:.ResourceArns,ContextEntries:.ContextEntries}' /tmp/hd-devops-node-passrole-wrong-service-sim.json > /tmp/hd-devops-principal-node-passrole-wrong-service-sim.json
aws iam simulate-principal-policy --cli-input-json file:///tmp/hd-devops-principal-node-passrole-wrong-service-sim.json --query 'EvaluationResults[].{Action:EvalActionName,Decision:EvalDecision,Missing:MissingContextValues}' --output table
aws iam list-attached-user-policies --user-name hd-devops --query 'AttachedPolicies[].PolicyName' --output table
aws iam list-role-policies --role-name hd-devops-k3s-cfn-exec --output table
aws iam list-attached-role-policies --role-name hd-devops-k3s-node-role --query 'AttachedPolicies[].PolicyName' --output table
aws iam get-instance-profile --instance-profile-name hd-devops-k3s-node-profile --query 'InstanceProfile.Roles[].RoleName' --output text
aws iam get-role --role-name hd-devops-k3s-cfn-exec --query 'Role.AssumeRolePolicyDocument.Statement[].Principal' --output json
aws iam get-user --user-name hd-devops --query 'User.UserName' --output text
```

Require CreateStack allowed only for the full approved EC2 resource type set; disallowed stack operations denied; operator PassRole limited to the named CloudFormation role; execution PassRole limited to the node role for EC2; and `HDDevOpsAmiReadOnly` still present. Summarize decisions only; never share raw ARNs or account IDs. Remove temporary policy and simulation files only after recording sanitized decisions:

```bash
rm -f /tmp/hd-devops-{operator-policy,cfn-execution-policy,cfn-exec-trust-policy,operator-findings,execution-findings,trust-findings,node-trust-findings,template-validation,operator-sim,resource-types-missing-sim,resource-types-extra-sim,passrole-sim,node-passrole-sim,node-passrole-wrong-service-sim,ssm-sim,ssm-document-check-false-sim,ssm-document-check-absent-sim,operator-mfa-false-sim,operator-mfa-missing-sim,passrole-mfa-false-sim,passrole-mfa-missing-sim,ssm-mfa-false-sim,ssm-mfa-missing-sim,runinstances-sim,runinstances-wrong-type,runinstances-wrong-volume,runinstances-wrong-ami,runinstances-wrong-tag,principal-operator-sim,principal-passrole-sim,principal-ssm-sim,principal-runinstances-sim}.json
```
## Provisioning (approval required)

Do not run until the owner explicitly approves spending the estimated credits and the account administrator has approved the template and execution role. From CloudShell:

```bash
export AWS_REGION=ap-southeast-1
export AWS_DEFAULT_REGION=ap-southeast-1
export HD_DEVOPS_PREFLIGHT_CONFIRMED=PASS
export HD_DEVOPS_CFN_ROLE_ARN='arn:aws:iam::<account-id>:role/hd-devops-k3s-cfn-exec'
export HD_DEVOPS_AWS_APPROVED=CREATE
bash scripts/aws/provision-k3s.sh
```

Set `HD_DEVOPS_PREFLIGHT_CONFIRMED=PASS` only because the reported preflight already succeeded; the provision script will not repeat it. It validates the CloudFormation template, requires a second exact `CREATE hd-devops-k3s` confirmation, and refuses to update/adopt an existing stack. It creates a tagged dedicated VPC/subnet/route, SG with only public TCP 80/443, a launch template, one EC2 instance, and an encrypted gp3 disk using the already administrator-created SSM node role/profile. SSH port 22 remains closed to the network. An ephemeral Ed25519 keypair is generated inside CloudShell; CloudFormation receives only its public half. The private key stays mode 0600 in CloudShell and supports package transfer over an SSM port-forwarded SSH connection as Ubuntu (root login and password authentication are disabled). IMDSv2 is required, K3s secrets encryption is enabled, and CloudFormation/instance termination protection are set in the initial stack create request. A failed creation is left in place for explicit inspection (`--disable-rollback`); do not run a broad cleanup. The script supplies the three approved resource tags using AWS CLI `Key=...,Value=...` syntax. The host installs checksum-pinned K3s and Helm v4.3.3, verifying both SHA-256 values before use. Do not run the script with a production FYP identity or data. The account administrator should review the template and resource-type allowlist before owner approval.

Run deployment only after provisioning approval and successful SSM/K3s readiness:

1. After provisioning, copy the stack's public IP and derive the sslip.io host in Windows PowerShell 5.1. On the clean, pushed checkout, publish the initial private images using the existing local Docker images:

   ```powershell
   $CommitSha = (git rev-parse HEAD).Trim().ToLowerInvariant()
   $ImageTag = "sha-$CommitSha"
   Write-Host "Use image tag $ImageTag for the deployment command"
   $PublicIp = Read-Host 'Public IPv4 from the hd-devops-k3s stack output'
   $Domain = ($PublicIp -replace '\.', '-') + '.sslip.io'
   .\scripts\aws\Publish-Images-GHCR.ps1 -Domain $Domain -GitHubUser 'YOUR_GITHUB_USERNAME'
   ```

   The script checks for these eight existing images and reuses them: `hd-devops-backend:1.0.0`, `hd-devops-ai:1.0.0`, `hd-devops-web:1.0.0`, `hd-devops-postgres:1.0.0`, `hd-devops-db-migrate:1.0.0`, `hd-devops-minio:1.0.0`, `hd-devops-minio-init:1.0.0`, and `hd-devops-fhir:1.0.0`. It builds only Admin and Flutter web once for the HTTPS API base. Docker must have an OS credential helper; authenticate with a short-lived GHCR `write:packages` token at the hidden Docker prompt and enter the script's exact `PUBLISH <full-commit-sha>` confirmation. Do not paste tokens in commands or save them in the repository. Keep all ten packages private, then confirm they exist under the immutable `sha-<full-commit-sha>` tag. The node deploy prompt later requires a short-lived `read:packages` token.
2. On the same clean checkout, create the package with Windows PowerShell 5.1, preserving repository-relative paths, and upload it through the CloudShell console file upload as `$HOME/hd-devops-package.zip`:

   ```powershell
   $PackageEntries = @('charts/healthdastaan', 'k8s/namespace.yaml', 'scripts/aws/deploy-k3s.sh', 'scripts/aws/verify-k3s.sh')
   Compress-Archive -Path $PackageEntries -DestinationPath (Join-Path $env:TEMP 'hd-devops-package.zip') -Force
   ```

   In CloudShell tab 1, start the SSM tunnel (fill in the instance ID from the stack output):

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
4. Run `sudo env HD_DEVOPS_DOMAIN=your-domain.example /opt/hd-devops/scripts/aws/verify-k3s.sh`. Inspect the report under `/opt/hd-devops/evidence/task-2.3/aws/` on the node; it captures node/workload/service/ingress/PVC/security summaries and HTTP status codes without reading Secret resources. The report file is root-only and may include IPs/hostnames. Review/redact it before copying it into the repository's `evidence/task-2.3/aws/`; do not add raw unreviewed logs. Capture only essential screenshots (node, ready replicas, services/Ingress/TLS, bound PVCs, and running app) directly into `evidence/task-2.3/aws/screenshots/` on the clean local checkout. Do not show credentials or account/session details.

   To retrieve the report through the existing SSM tunnel, while connected to the node run:

   ```bash
   REPORT="$(sudo find /opt/hd-devops/evidence/task-2.3/aws -maxdepth 1 -type f -name 'verification-*.txt' -printf '%T@ %p\n' | sort -nr | head -1 | cut -d' ' -f2-)"
   sudo install -o ubuntu -g ubuntu -m 0600 "$REPORT" /home/ubuntu/hd-devops-verification.txt
   ```

   In CloudShell's second tab (port-forwarding session still active), copy it from the node:

   ```bash
   scp -P 2222 -i "$HOME/.ssh/hd-devops-k3s-cloudshell" -o StrictHostKeyChecking=accept-new ubuntu@localhost:/home/ubuntu/hd-devops-verification.txt "$HOME/hd-devops-verification.txt"
   ```

   Review and sanitize it before using the CloudShell file-download control to save it in the local repository evidence folder. Remove temporary node/CloudShell copies after verifying the sanitized local file.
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

`evidence/task-2.3/aws/README.md` records preparation and the owner-reported current node recovery/deployment facts. The pre-deployment public homepage screenshot is stored separately at `evidence/phase-4/before.png`; the earlier untracked screenshot and review ZIP remain untouched. Capture future node/workload screenshots only after reviewing them for account identifiers, domains, tokens, sessions and secrets. Do not infer authentication, persistence, pod recovery or rollback success from node/system readiness.

Known application limits from Task 2.3 remain: AI inference returns HTTP 501, admin MFA is not fully verified, and seven moderate dependency advisories were recorded. Manual GHCR publication is owner-reported complete; automated publishing is pending Task 2.4. CI/CD and monitoring are being prepared in this feature branch but are not yet live. AWS credits and current account spend remain unverified from this workstation.
