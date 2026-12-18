#!/usr/bin/env bash
set -euo pipefail

readonly REGION="ap-southeast-1"
readonly INSTANCE_TYPE="m7i-flex.large"
readonly AMI_PARAMETER="/aws/service/canonical/ubuntu/server/24.04/stable/current/amd64/hvm/ebs-gp3/ami-id"

command -v aws >/dev/null || { echo 'BLOCKED: AWS CLI is required in CloudShell.' >&2; exit 2; }
command -v jq >/dev/null || { echo 'BLOCKED: jq is required in CloudShell.' >&2; exit 2; }

echo "Read-only preflight target: $REGION / $INSTANCE_TYPE / Ubuntu 24.04 amd64 / encrypted 40 GiB gp3"
if ! aws sts get-caller-identity --region "$REGION" >/dev/null; then
  echo 'BLOCKED: current CloudShell identity check failed. Do not retry a local login; resolve CloudShell IAM access.' >&2
  exit 3
fi

type_info="$(aws ec2 describe-instance-types --region "$REGION" --instance-types "$INSTANCE_TYPE" --output json)"
printf '%s\n' "$type_info" | jq -er '
  .InstanceTypes[0] |
  "Instance specification: \(.InstanceType), \(.VCpuInfo.DefaultVCpus) vCPU, \(.MemoryInfo.SizeInMiB / 1024) GiB, architecture \(.ProcessorInfo.SupportedArchitectures | join(","))"'

offerings="$(aws ec2 describe-instance-type-offerings --region "$REGION" --location-type availability-zone --filters "Name=instance-type,Values=$INSTANCE_TYPE" --output json)"
azs="$(printf '%s\n' "$offerings" | jq -r '[.InstanceTypeOfferings[].Location] | sort | join(" ")')"
if [[ -z "$azs" ]]; then
  echo 'BLOCKED: this type is not currently offered in any Singapore AZ returned by the API.' >&2
  exit 4
fi
echo "AZ offerings (availability only, not capacity): $azs"

ami="$(aws ssm get-parameter --region "$REGION" --name "$AMI_PARAMETER" --query 'Parameter.Value' --output text 2>/dev/null || true)"
if [[ "$ami" == ami-* ]]; then
  echo "Canonical Ubuntu 24.04 amd64 AMI parameter resolves: $ami"
else
  echo 'BLOCKED: CloudShell principal cannot resolve the Canonical Ubuntu 24.04 AMI parameter.' >&2
  exit 5
fi

quota="$(aws service-quotas get-service-quota --region "$REGION" --service-code ec2 --quota-code L-1216C47A --query 'Quota.Value' --output text 2>/dev/null || true)"
if [ -n "$quota" ] && [ "$quota" != "None" ]; then
  printf 'EC2 On-Demand Standard vCPU quota: %s; this node needs 2 vCPU. Current account usage/remaining quota was not queried.\n' "$quota"
else
  echo 'Quota limit and current usage are unverified; ask the account administrator to confirm at least 2 vCPU are available.'
fi

cat <<'EOF'
Capacity: NOT CONFIRMED. EC2 instance-type offerings only show regional/AZ support. AWS does not expose guaranteed On-Demand spare capacity through a read-only query; actual placement can still fail with InsufficientInstanceCapacity. This script never calls RunInstances, reserves capacity, or creates resources.

Indicative list-price estimate (USD, ap-southeast-1, 730 hours): EC2 $87.38 + 40 GiB gp3 $7.68 + one public IPv4 $3.65 = $98.71/month. Basic metrics, platform IPv4, data transfer, taxes, external domain charges and retained snapshots/volumes can change the bill. Use the AWS Pricing API/Calculator and Billing credits page before approval.
EOF
