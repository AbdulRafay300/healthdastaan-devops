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

3. Owner-reported CloudShell preflight result: Singapore, `m7i-flex.large` offered, Ubuntu AMI resolved, 5-vCPU On-Demand quota, zero running/pending instances at check time, $115.02 credits, and the narrow `HDDevOpsAmiReadOnly` permission added. This is recorded as manually supplied evidence, not independently verified here. An AZ offering is not live capacity and the credit balance may change. The script checks identity, specs, AZ offerings, AMI parameter and quota limit; it does not query current account-wide usage. Avoid repeating it unless values have changed before creation. Never include caller identity/account IDs in shared evidence.

## Administrator IAM validation, simulation and attachment

The account administrator should run this section in CloudShell from the reviewed `feature/aws-deployment` checkout. Verify the intended DevOps account, retain MFA, and keep the account ID private. These policy drafts were tightened after earlier owner-reported preflight/simulation results; **those old simulations do not validate this revised policy**. Run the validations and simulations below on the current files before attaching anything. No provisioning is part of this section. Do not overwrite or remove the existing `HDDevOpsAmiReadOnly` permission. Review all Access Analyzer findings; simulation is not proof that CloudFormation will succeed ([AWS validation guidance](https://docs.aws.amazon.com/IAM/latest/UserGuide/access-analyzer-policy-validation.html), [simulator limitations](https://docs.aws.amazon.com/IAM/latest/UserGuide/access_policies_testing-policies.html)).

### Package and upload the IAM review files

From Windows PowerShell 5.1, create the review ZIP using only the three policy drafts and this validation guide:

```powershell
$Repo = 'C:\DevOps\healthdastaan-devops'
$Stage = Join-Path $env:TEMP 'hd-devops-iam-review-stage'
$Zip = Join-Path $Repo 'evidence\task-2.3\aws\hd-devops-iam-review.zip'
New-Item -ItemType Directory -Force -Path (Join-Path $Stage 'aws\iam') | Out-Null
New-Item -ItemType Directory -Force -Path (Join-Path $Stage 'docs') | Out-Null
Copy-Item (Join-Path $Repo 'aws\iam\hd-devops-operator-policy.json') (Join-Path $Stage 'aws\iam\') -Force
Copy-Item (Join-Path $Repo 'aws\iam\hd-devops-cfn-execution-policy.json') (Join-Path $Stage 'aws\iam\') -Force
Copy-Item (Join-Path $Repo 'aws\iam\hd-devops-cfn-exec-trust-policy.json') (Join-Path $Stage 'aws\iam\') -Force
Copy-Item (Join-Path $Repo 'docs\aws-k3s.md') (Join-Path $Stage 'docs\') -Force
Compress-Archive -Path (Join-Path $Stage '*') -DestinationPath $Zip -Force
Get-FileHash -Algorithm SHA256 $Zip
```

In the AWS CloudShell console, choose **Actions → Upload file**, select the printed ZIP path, and upload it to the CloudShell home directory. Then extract and verify the package:

```bash
set -euo pipefail
mkdir -m 700 -p "$HOME/hd-devops-iam-review"
unzip -q "$HOME/hd-devops-iam-review.zip" -d "$HOME/hd-devops-iam-review"
cd "$HOME/hd-devops-iam-review"
find aws/iam docs -maxdepth 2 -type f -print | sort
jq -e . aws/iam/hd-devops-operator-policy.json aws/iam/hd-devops-cfn-execution-policy.json aws/iam/hd-devops-cfn-exec-trust-policy.json >/dev/null
```

Use these extracted files as the inputs in the following procedure; keep generated account-specific copies private under `/tmp`.

### Prepare and validate the reviewed drafts

```bash
set -euo pipefail
cd "$HOME/hd-devops-iam-review"
export AWS_REGION=ap-southeast-1 AWS_DEFAULT_REGION=ap-southeast-1
ACCOUNT_ID="$(aws sts get-caller-identity --query Account --output text)"
ROLE_ARN="arn:aws:iam::${ACCOUNT_ID}:role/hd-devops-k3s-cfn-exec"
STACK_ARN="arn:aws:cloudformation:ap-southeast-1:${ACCOUNT_ID}:stack/hd-devops-k3s/simulation"

sed "s/<ACCOUNT_ID>/${ACCOUNT_ID}/g" aws/iam/hd-devops-operator-policy.json > /tmp/hd-devops-operator-policy.json
sed "s/<ACCOUNT_ID>/${ACCOUNT_ID}/g" aws/iam/hd-devops-cfn-execution-policy.json > /tmp/hd-devops-cfn-execution-policy.json
sed "s/<ACCOUNT_ID>/${ACCOUNT_ID}/g" aws/iam/hd-devops-cfn-exec-trust-policy.json > /tmp/hd-devops-cfn-exec-trust-policy.json
jq -e . /tmp/hd-devops-operator-policy.json /tmp/hd-devops-cfn-execution-policy.json /tmp/hd-devops-cfn-exec-trust-policy.json >/dev/null

aws accessanalyzer validate-policy --policy-type IDENTITY_POLICY --policy-document file:///tmp/hd-devops-operator-policy.json --region ap-southeast-1 > /tmp/hd-devops-operator-findings.json
aws accessanalyzer validate-policy --policy-type IDENTITY_POLICY --policy-document file:///tmp/hd-devops-cfn-execution-policy.json --region ap-southeast-1 > /tmp/hd-devops-execution-findings.json
aws accessanalyzer validate-policy --policy-type RESOURCE_POLICY --validate-policy-resource-type AWS::IAM::AssumeRolePolicyDocument --policy-document file:///tmp/hd-devops-cfn-exec-trust-policy.json --region ap-southeast-1 > /tmp/hd-devops-trust-findings.json
for f in /tmp/hd-devops-operator-findings.json /tmp/hd-devops-execution-findings.json /tmp/hd-devops-trust-findings.json; do jq -r '.findings[]? | [.findingType,.issueCode,.findingDetails] | @tsv' "$f"; done
```

Stop on unresolved `ERROR` or `SECURITY_WARNING`; review each warning/suggestion with the account administrator. Compare the CloudFormation resource-type list against `aws/k3s/stack.yaml` and `scripts/aws/provision-k3s.sh`. The explicit `Null: false` condition is intentional: `ForAllValues:StringEquals` alone can evaluate true when the key is absent.

### Simulate the operator and session boundaries

```bash
jq -n --arg policy "$(cat /tmp/hd-devops-operator-policy.json)" --arg stack "$STACK_ARN" --arg role "$ROLE_ARN" '{PolicyInputList:[$policy],ActionNames:["cloudformation:CreateStack","cloudformation:UpdateStack","cloudformation:DeleteStack","cloudformation:UpdateTerminationProtection"],ResourceArns:[$stack],ContextEntries:[{ContextKeyName:"aws:RequestedRegion",ContextKeyValues:["ap-southeast-1"],ContextKeyType:"string"},{ContextKeyName:"aws:MultiFactorAuthPresent",ContextKeyValues:["true"],ContextKeyType:"boolean"},{ContextKeyName:"aws:RequestTag/Project",ContextKeyValues:["hd-devops"],ContextKeyType:"string"},{ContextKeyName:"cloudformation:RoleArn",ContextKeyValues:[$role],ContextKeyType:"string"},{ContextKeyName:"cloudformation:ResourceTypes",ContextKeyValues:["AWS::EC2::VPC","AWS::EC2::Subnet","AWS::EC2::InternetGateway","AWS::EC2::VPCGatewayAttachment","AWS::EC2::RouteTable","AWS::EC2::Route","AWS::EC2::SubnetRouteTableAssociation","AWS::EC2::SecurityGroup","AWS::EC2::KeyPair","AWS::IAM::Role","AWS::IAM::InstanceProfile","AWS::EC2::LaunchTemplate","AWS::EC2::Instance"],ContextKeyType:"stringList"}]}' > /tmp/hd-devops-operator-sim.json
aws iam simulate-custom-policy --cli-input-json file:///tmp/hd-devops-operator-sim.json --query 'EvaluationResults[].{Action:EvalActionName,Decision:EvalDecision,Missing:MissingContextValues}' --output table
jq ' .ContextEntries |= map(select(.ContextKeyName != "cloudformation:ResourceTypes"))' /tmp/hd-devops-operator-sim.json > /tmp/hd-devops-resource-types-missing-sim.json
aws iam simulate-custom-policy --cli-input-json file:///tmp/hd-devops-resource-types-missing-sim.json --query 'EvaluationResults[?EvalActionName==`cloudformation:CreateStack`].{Action:EvalActionName,Decision:EvalDecision,Missing:MissingContextValues}' --output table
jq '(.ContextEntries[] | select(.ContextKeyName == "cloudformation:ResourceTypes").ContextKeyValues) = ["AWS::EC2::VPC","AWS::S3::Bucket"]' /tmp/hd-devops-operator-sim.json > /tmp/hd-devops-resource-types-extra-sim.json
aws iam simulate-custom-policy --cli-input-json file:///tmp/hd-devops-resource-types-extra-sim.json --query 'EvaluationResults[?EvalActionName==`cloudformation:CreateStack`].{Action:EvalActionName,Decision:EvalDecision}' --output table

jq -n --arg policy "$(cat /tmp/hd-devops-operator-policy.json)" --arg role "$ROLE_ARN" '{PolicyInputList:[$policy],ActionNames:["iam:PassRole"],ResourceArns:[$role],ContextEntries:[{ContextKeyName:"iam:PassedToService",ContextKeyValues:["cloudformation.amazonaws.com"],ContextKeyType:"string"},{ContextKeyName:"aws:MultiFactorAuthPresent",ContextKeyValues:["true"],ContextKeyType:"boolean"}]}' > /tmp/hd-devops-passrole-sim.json
aws iam simulate-custom-policy --cli-input-json file:///tmp/hd-devops-passrole-sim.json --query 'EvaluationResults[].{Action:EvalActionName,Decision:EvalDecision,Missing:MissingContextValues}' --output table

INSTANCE="arn:aws:ec2:ap-southeast-1:${ACCOUNT_ID}:instance/i-0123456789abcdef0"
DOCUMENT='arn:aws:ssm:ap-southeast-1::document/AWS-StartPortForwardingSession'
jq -n --arg policy "$(cat /tmp/hd-devops-operator-policy.json)" --arg instance "$INSTANCE" --arg document "$DOCUMENT" '{PolicyInputList:[$policy],ActionNames:["ssm:StartSession"],ResourceArns:[$instance,$document],ContextEntries:[{ContextKeyName:"aws:RequestedRegion",ContextKeyValues:["ap-southeast-1"],ContextKeyType:"string"},{ContextKeyName:"aws:MultiFactorAuthPresent",ContextKeyValues:["true"],ContextKeyType:"boolean"},{ContextKeyName:"ssm:resourceTag/Project",ContextKeyValues:["hd-devops"],ContextKeyType:"string"},{ContextKeyName:"ssm:SessionDocumentAccessCheck",ContextKeyValues:["true"],ContextKeyType:"boolean"}]}' > /tmp/hd-devops-ssm-sim.json
aws iam simulate-custom-policy --cli-input-json file:///tmp/hd-devops-ssm-sim.json --query 'EvaluationResults[].{Action:EvalActionName,Resource:EvalResourceName,Decision:EvalDecision,Missing:MissingContextValues}' --output table
jq '(.ContextEntries[] | select(.ContextKeyName == "ssm:SessionDocumentAccessCheck").ContextKeyValues) = ["false"]' /tmp/hd-devops-ssm-sim.json > /tmp/hd-devops-ssm-document-check-false-sim.json
aws iam simulate-custom-policy --cli-input-json file:///tmp/hd-devops-ssm-document-check-false-sim.json --query 'EvaluationResults[].{Action:EvalActionName,Resource:EvalResourceName,Decision:EvalDecision}' --output table

for f in operator passrole ssm; do
  jq '(.ContextEntries[] | select(.ContextKeyName == "aws:MultiFactorAuthPresent").ContextKeyValues) = ["false"]' "/tmp/hd-devops-${f}-sim.json" > "/tmp/hd-devops-${f}-mfa-false-sim.json"
  aws iam simulate-custom-policy --cli-input-json "file:///tmp/hd-devops-${f}-mfa-false-sim.json" --query 'EvaluationResults[].{Action:EvalActionName,Decision:EvalDecision}' --output table
  jq '.ContextEntries |= map(select(.ContextKeyName != "aws:MultiFactorAuthPresent"))' "/tmp/hd-devops-${f}-sim.json" > "/tmp/hd-devops-${f}-mfa-missing-sim.json"
  aws iam simulate-custom-policy --cli-input-json "file:///tmp/hd-devops-${f}-mfa-missing-sim.json" --query 'EvaluationResults[].{Action:EvalActionName,Decision:EvalDecision}' --output table
done
```

Expected: only `CreateStack` is allowed among the four stack operations; missing or extra resource types deny it. PassRole and the tagged instance plus exact port-forward document session are allowed with MFA. The session-document check set false must not allow. Every MFA-false/missing case must be explicitly denied. Stop if results differ or required context is missing.

### Simulate resource-specific EC2 launch authorization

The EC2 execution policy mirrors the template: Canonical Ubuntu AMI/snapshots; `m7i-flex.large`; IMDSv2 required and hop limit 1; tagged launch template, key pair, subnet, security group, ENI; and an encrypted 40-GiB gp3 root volume (3000 IOPS/125 MiB/s). RunInstances authorization checks each resource type separately, so simulate the individual ARN/context pairs below. These are synthetic resource identifiers; they do not create resources.

```bash
EXEC_POLICY="$(cat /tmp/hd-devops-cfn-execution-policy.json)"
SIM_CONTEXT='[{"ContextKeyName":"aws:RequestedRegion","ContextKeyValues":["ap-southeast-1"],"ContextKeyType":"string"},{"ContextKeyName":"aws:RequestTag/Project","ContextKeyValues":["hd-devops"],"ContextKeyType":"string"},{"ContextKeyName":"aws:ResourceTag/Project","ContextKeyValues":["hd-devops"],"ContextKeyType":"string"},{"ContextKeyName":"ec2:Owner","ContextKeyValues":["099720109477"],"ContextKeyType":"string"},{"ContextKeyName":"ec2:InstanceType","ContextKeyValues":["m7i-flex.large"],"ContextKeyType":"string"},{"ContextKeyName":"ec2:MetadataHttpTokens","ContextKeyValues":["required"],"ContextKeyType":"string"},{"ContextKeyName":"ec2:MetadataHttpEndpoint","ContextKeyValues":["enabled"],"ContextKeyType":"string"},{"ContextKeyName":"ec2:MetadataHttpPutResponseHopLimit","ContextKeyValues":["1"],"ContextKeyType":"numeric"},{"ContextKeyName":"ec2:VolumeType","ContextKeyValues":["gp3"],"ContextKeyType":"string"},{"ContextKeyName":"ec2:Encrypted","ContextKeyValues":["true"],"ContextKeyType":"boolean"},{"ContextKeyName":"ec2:VolumeSize","ContextKeyValues":["40"],"ContextKeyType":"numeric"},{"ContextKeyName":"ec2:VolumeIops","ContextKeyValues":["3000"],"ContextKeyType":"numeric"},{"ContextKeyName":"ec2:VolumeThroughput","ContextKeyValues":["125"],"ContextKeyType":"numeric"}]'
for arn in \
  "arn:aws:ec2:ap-southeast-1::image/ami-0123456789abcdef0" \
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

Each of those nine synthetic-resource simulations must return `allowed` with no missing context. Additionally change the instance type to `m7i-flex.xlarge`, the volume size to `41`, the Project tag to another value, and AMI/snapshot owner to another value one at a time; the corresponding resource simulation must not allow `RunInstances`. IAM simulation has limits and does not establish real placement capacity or guarantee CloudFormation rollback.

The following copy-paste checks cover the instance and volume negative cases. They use the exact synthetic ARNs and context from the matching positive checks above:

```bash
INSTANCE_ARN="arn:aws:ec2:ap-southeast-1:${ACCOUNT_ID}:instance/i-0123456789abcdef0"
VOLUME_ARN="arn:aws:ec2:ap-southeast-1:${ACCOUNT_ID}:volume/vol-0123456789abcdef0"
jq -n --arg policy "$EXEC_POLICY" --arg arn "$INSTANCE_ARN" --argjson context "$SIM_CONTEXT" '([$context[] | select(.ContextKeyName != "ec2:VolumeType" and .ContextKeyName != "ec2:Encrypted" and .ContextKeyName != "ec2:VolumeSize" and .ContextKeyName != "ec2:VolumeIops" and .ContextKeyName != "ec2:VolumeThroughput")] | . as $ctx | {PolicyInputList:[$policy],ActionNames:["ec2:RunInstances"],ResourceArns:[$arn],ContextEntries:($ctx | map(if .ContextKeyName == "ec2:InstanceType" then .ContextKeyValues=["m7i-flex.xlarge"] else . end))})' > /tmp/hd-devops-runinstances-wrong-type.json
aws iam simulate-custom-policy --cli-input-json file:///tmp/hd-devops-runinstances-wrong-type.json --query 'EvaluationResults[].{Action:EvalActionName,Decision:EvalDecision,Missing:MissingContextValues}' --output table
jq -n --arg policy "$EXEC_POLICY" --arg arn "$VOLUME_ARN" --argjson context "$SIM_CONTEXT" '{PolicyInputList:[$policy],ActionNames:["ec2:RunInstances"],ResourceArns:[$arn],ContextEntries:[$context[] | select(.ContextKeyName == "aws:RequestedRegion" or .ContextKeyName == "aws:RequestTag/Project" or .ContextKeyName == "ec2:VolumeType" or .ContextKeyName == "ec2:Encrypted" or .ContextKeyName == "ec2:VolumeSize" or .ContextKeyName == "ec2:VolumeIops" or .ContextKeyName == "ec2:VolumeThroughput") | if .ContextKeyName == "ec2:VolumeSize" then .ContextKeyValues=["41"] else . end]}' > /tmp/hd-devops-runinstances-wrong-volume.json
aws iam simulate-custom-policy --cli-input-json file:///tmp/hd-devops-runinstances-wrong-volume.json --query 'EvaluationResults[].{Action:EvalActionName,Decision:EvalDecision,Missing:MissingContextValues}' --output table
```

Both negative simulations must be non-allow decisions. Also run the image-owner and Project-tag negative cases by changing the corresponding one context value in the matching image/instance simulation; they must not allow. Keep simulation output sanitized.

For copy-paste image-owner and Project-tag negatives, run:

```bash
IMAGE_ARN='arn:aws:ec2:ap-southeast-1::image/ami-0123456789abcdef0'
jq -n --arg policy "$EXEC_POLICY" --arg arn "$IMAGE_ARN" --argjson context "$SIM_CONTEXT" '{PolicyInputList:[$policy],ActionNames:["ec2:RunInstances"],ResourceArns:[$arn],ContextEntries:[$context[] | select(.ContextKeyName == "aws:RequestedRegion" or .ContextKeyName == "ec2:Owner") | if .ContextKeyName == "ec2:Owner" then .ContextKeyValues=["123456789012"] else . end]}' > /tmp/hd-devops-runinstances-wrong-owner.json
aws iam simulate-custom-policy --cli-input-json file:///tmp/hd-devops-runinstances-wrong-owner.json --query 'EvaluationResults[].{Action:EvalActionName,Decision:EvalDecision,Missing:MissingContextValues}' --output table
jq -n --arg policy "$EXEC_POLICY" --arg arn "$INSTANCE_ARN" --argjson context "$SIM_CONTEXT" '{PolicyInputList:[$policy],ActionNames:["ec2:RunInstances"],ResourceArns:[$arn],ContextEntries:[$context[] | select(.ContextKeyName == "aws:RequestedRegion" or .ContextKeyName == "aws:RequestTag/Project" or .ContextKeyName == "ec2:InstanceType" or .ContextKeyName == "ec2:MetadataHttpTokens" or .ContextKeyName == "ec2:MetadataHttpEndpoint" or .ContextKeyName == "ec2:MetadataHttpPutResponseHopLimit") | if .ContextKeyName == "aws:RequestTag/Project" then .ContextKeyValues=["unrelated"] else . end]}' > /tmp/hd-devops-runinstances-wrong-tag.json
aws iam simulate-custom-policy --cli-input-json file:///tmp/hd-devops-runinstances-wrong-tag.json --query 'EvaluationResults[].{Action:EvalActionName,Decision:EvalDecision,Missing:MissingContextValues}' --output table
```

Rollback permissions are intentionally limited to tagged `Project=hd-devops` infrastructure and the exact node role/profile. `ec2:TerminateInstances` is present only in the tagged-resource rollback statement so CloudFormation can unwind a failed create. There is no `ec2:DeleteVolume`, stack delete, stack update or termination-protection permission; the template retains its encrypted root EBS disk when the instance/stack is later removed, so disk charges continue until separately reviewed. CloudFormation's KeyPair rollback check uses `ssm:DeleteParameter` only under `parameter/ec2/keypair/*`; no general Parameter Store write/read access is added. The operator's MFA Deny covers CreateStack, PassRole, and SSM start/resume/terminate; SSM StartSession is restricted to the tagged instance and exact `AWS-StartPortForwardingSession` document with the document-access check required.

### Attach only after administrator review

These commands make account changes; run them only after the administrator approves the findings and simulations. `create-role` and `create-policy` fail if their global names already exist; stop and inspect rather than adopting or replacing an existing role/policy. Preserve `HDDevOpsAmiReadOnly`.

```bash
aws iam create-role --role-name hd-devops-k3s-cfn-exec --description 'Scoped CloudFormation execution for hd-devops-k3s' --assume-role-policy-document file:///tmp/hd-devops-cfn-exec-trust-policy.json --tags Key=Project,Value=hd-devops Key=Environment,Value=evaluation
aws iam put-role-policy --role-name hd-devops-k3s-cfn-exec --policy-name HDDevOpsK3sExecution --policy-document file:///tmp/hd-devops-cfn-execution-policy.json
aws iam create-policy --path /hd-devops/ --policy-name HDDevOpsK3sOperator --description 'MFA-gated named-stack operator for hd-devops K3s' --policy-document file:///tmp/hd-devops-operator-policy.json
aws iam attach-user-policy --user-name hd-devops --policy-arn "arn:aws:iam::${ACCOUNT_ID}:policy/hd-devops/HDDevOpsK3sOperator"
```

If organization policy requires pre-attachment validation or a permissions boundary, stop and ask the administrator to apply that process. After attachment, repeat principal-policy simulations using the same JSON payloads with `PolicySourceArn` replacing `PolicyInputList`, and verify allowed/denied cases still match. Remove temporary policy/simulation files after the administrator records sanitized decisions:

Exact principal-policy command examples (run only after attaching the policy) are:

```bash
USER_ARN="arn:aws:iam::${ACCOUNT_ID}:user/hd-devops"
jq --arg principal "$USER_ARN" '{PolicySourceArn:$principal,ActionNames:.ActionNames,ResourceArns:.ResourceArns,ContextEntries:.ContextEntries}' /tmp/hd-devops-operator-sim.json > /tmp/hd-devops-principal-operator-sim.json
aws iam simulate-principal-policy --cli-input-json file:///tmp/hd-devops-principal-operator-sim.json --query 'EvaluationResults[].{Action:EvalActionName,Decision:EvalDecision,Missing:MissingContextValues}' --output table
jq --arg principal "$USER_ARN" '{PolicySourceArn:$principal,ActionNames:.ActionNames,ResourceArns:.ResourceArns,ContextEntries:.ContextEntries}' /tmp/hd-devops-passrole-sim.json > /tmp/hd-devops-principal-passrole-sim.json
aws iam simulate-principal-policy --cli-input-json file:///tmp/hd-devops-principal-passrole-sim.json --query 'EvaluationResults[].{Action:EvalActionName,Decision:EvalDecision,Missing:MissingContextValues}' --output table
jq --arg principal "$USER_ARN" '{PolicySourceArn:$principal,ActionNames:.ActionNames,ResourceArns:.ResourceArns,ContextEntries:.ContextEntries}' /tmp/hd-devops-ssm-sim.json > /tmp/hd-devops-principal-ssm-sim.json
aws iam simulate-principal-policy --cli-input-json file:///tmp/hd-devops-principal-ssm-sim.json --query 'EvaluationResults[].{Action:EvalActionName,Resource:EvalResourceName,Decision:EvalDecision,Missing:MissingContextValues}' --output table
```

The EC2 launch checks above are custom-policy simulations for the execution policy. After role creation, run the following principal simulations with the same per-resource inputs; require the same allow/deny outcomes. Do not proceed if effective principal results differ.

```bash
EXEC_ROLE_ARN="arn:aws:iam::${ACCOUNT_ID}:role/hd-devops-k3s-cfn-exec"
for arn in \
  "arn:aws:ec2:ap-southeast-1::image/ami-0123456789abcdef0" \
  "arn:aws:ec2:ap-southeast-1:099720109477:snapshot/snap-0123456789abcdef0" \
  "arn:aws:ec2:ap-southeast-1:${ACCOUNT_ID}:instance/i-0123456789abcdef0" \
  "arn:aws:ec2:ap-southeast-1:${ACCOUNT_ID}:launch-template/lt-0123456789abcdef0" \
  "arn:aws:ec2:ap-southeast-1:${ACCOUNT_ID}:key-pair/hd-devops-k3s-cloudshell" \
  "arn:aws:ec2:ap-southeast-1:${ACCOUNT_ID}:subnet/subnet-0123456789abcdef0" \
  "arn:aws:ec2:ap-southeast-1:${ACCOUNT_ID}:security-group/sg-0123456789abcdef0" \
  "arn:aws:ec2:ap-southeast-1:${ACCOUNT_ID}:network-interface/eni-0123456789abcdef0" \
  "arn:aws:ec2:ap-southeast-1:${ACCOUNT_ID}:volume/vol-0123456789abcdef0"; do
  jq -n --arg principal "$EXEC_ROLE_ARN" --arg arn "$arn" --argjson context "$SIM_CONTEXT" '{PolicySourceArn:$principal,ActionNames:["ec2:RunInstances"],ResourceArns:[$arn],ContextEntries:$context}' > /tmp/hd-devops-principal-runinstances-sim.json
  aws iam simulate-principal-policy --cli-input-json file:///tmp/hd-devops-principal-runinstances-sim.json --query 'EvaluationResults[].{Action:EvalActionName,Resource:EvalResourceName,Decision:EvalDecision,Missing:MissingContextValues}' --output table
done
```

Confirm the resulting effective identity configuration and preserve the pre-existing read-only permission:

```bash
aws iam list-attached-user-policies --user-name hd-devops --query 'AttachedPolicies[].PolicyName' --output table
aws iam list-role-policies --role-name hd-devops-k3s-cfn-exec --output table
aws iam get-role --role-name hd-devops-k3s-cfn-exec --query 'Role.AssumeRolePolicyDocument.Statement[].Principal' --output json
aws iam get-user --user-name hd-devops --query 'User.UserName' --output text
```

`HDDevOpsAmiReadOnly` and `HDDevOpsK3sOperator` should both remain attached to `hd-devops`; the execution role should show the reviewed trust principal and only `HDDevOpsK3sExecution` as its inline policy. The principal simulations above must show the approved positive decisions and expected implicit/explicit denies. Do not share raw ARNs or account IDs in evidence.

```bash
rm -f /tmp/hd-devops-{operator-policy,cfn-execution-policy,cfn-exec-trust-policy,operator-findings,execution-findings,trust-findings,operator-sim,resource-types-missing-sim,resource-types-extra-sim,passrole-sim,ssm-sim,ssm-document-check-false-sim,operator-mfa-false-sim,operator-mfa-missing-sim,passrole-mfa-false-sim,passrole-mfa-missing-sim,ssm-mfa-false-sim,ssm-mfa-missing-sim,runinstances-sim,runinstances-wrong-type,runinstances-wrong-volume,runinstances-wrong-owner,runinstances-wrong-tag,principal-operator-sim,principal-passrole-sim,principal-ssm-sim,principal-runinstances-sim}.json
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

Set `HD_DEVOPS_PREFLIGHT_CONFIRMED=PASS` only because the reported preflight already succeeded; the provision script will not repeat it. It validates the CloudFormation template, requires a second exact `CREATE hd-devops-k3s` confirmation, and refuses to update/adopt an existing stack. It creates a tagged dedicated VPC/subnet/route, SG with only public TCP 80/443, one EC2 instance, encrypted gp3 disk, and an SSM-only node role. SSH port 22 remains closed to the network. An ephemeral Ed25519 keypair is generated inside CloudShell; CloudFormation receives only its public half. The private key stays mode 0600 in CloudShell and supports package transfer over an SSM port-forwarded SSH connection as Ubuntu (root login and password authentication are disabled). IMDSv2 is required, K3s secrets encryption is enabled, and CloudFormation/instance termination protection are set in the initial stack create request. A failed creation is left for explicit inspection (`DO_NOTHING`); do not run a broad cleanup. The host installs checksum-pinned K3s and Helm v4.3.3, verifying both SHA-256 values before use. Do not run the script with a production FYP identity or data. The account administrator should review the template and resource-type allowlist before owner approval.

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

`evidence/task-2.3/aws/README.md` tracks this preparation. This branch contains no AWS deployment screenshots or live verification logs because AWS authentication is unavailable locally and CloudShell has not been used here. After an approved deployment, capture only the node, ready workloads, services, ingress, bound PVCs, and browser application screens; redact account IDs, domains if private, tokens, session identifiers and any secret values. Do not claim public URL, auth, data persistence, pod recovery or rollback success until the corresponding live checks have run.

Known application limits from Task 2.3 remain: AI inference endpoint returns HTTP 501, admin MFA is not fully verified, and seven moderate dependency advisories were recorded. Automated GHCR publishing is pending Task 2.4. No CI/CD, monitoring or AWS provisioning is included in this preparation.
