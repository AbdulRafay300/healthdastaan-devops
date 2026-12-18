#!/usr/bin/env bash
set -euo pipefail
umask 077

readonly REGION="ap-southeast-1"
readonly STACK="hd-devops-k3s"
readonly UBUNTU_AMI_ID="ami-0a62fb279d5f0d05e"
readonly KEY_DIR="${HOME}/.ssh"
readonly KEY_PATH="${KEY_DIR}/hd-devops-k3s-cloudshell"
readonly SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
readonly TEMPLATE="${SCRIPT_DIR}/../../aws/k3s/stack.yaml"

if [[ "${HD_DEVOPS_AWS_APPROVED:-}" != "CREATE" ]]; then
  echo 'BLOCKED: provisioning requires prior owner approval. After approval only, set HD_DEVOPS_AWS_APPROVED=CREATE.' >&2
  exit 20
fi
if [[ "${HD_DEVOPS_PREFLIGHT_CONFIRMED:-}" != "PASS" ]]; then
  echo 'BLOCKED: review the completed CloudShell preflight and set HD_DEVOPS_PREFLIGHT_CONFIRMED=PASS; this script will not repeat it.' >&2
  exit 26
fi
if [[ "${HD_DEVOPS_CFN_ROLE_ARN:-}" != arn:aws:iam::*:role/hd-devops-k3s-cfn-exec ]]; then
  echo 'BLOCKED: set HD_DEVOPS_CFN_ROLE_ARN to the reviewed hd-devops-k3s-cfn-exec role ARN.' >&2
  exit 21
fi
configured_region="${AWS_REGION:-${AWS_DEFAULT_REGION:-$(aws configure get region 2>/dev/null || true)}}"
if [[ "$configured_region" != "$REGION" ]]; then
  echo "BLOCKED: set the CloudShell AWS CLI region to $REGION; this script will not change it." >&2
  exit 22
fi
if ! grep -Fq "Default: ${UBUNTU_AMI_ID}" "$TEMPLATE" || ! grep -Fq "AllowedValues: [${UBUNTU_AMI_ID}]" "$TEMPLATE"; then
  echo "BLOCKED: template must pin UbuntuAmiId to the authorized ${UBUNTU_AMI_ID}." >&2
  exit 27
fi
if aws cloudformation describe-stacks --region "$REGION" --stack-name "$STACK" >/dev/null 2>&1; then
  echo "BLOCKED: stack $STACK already exists. Refusing to update or adopt it." >&2
  exit 23
fi
aws cloudformation validate-template --region "$REGION" --template-body "file://${TEMPLATE}" >/dev/null

mkdir -p -m 0700 "$KEY_DIR"
chmod 0700 "$KEY_DIR"
if [[ ! -s "${KEY_PATH}.pub" ]]; then
  if [[ -e "$KEY_PATH" ]]; then
    echo "BLOCKED: private key exists without its public key: $KEY_PATH" >&2
    exit 24
  fi
  ssh-keygen -q -t ed25519 -C 'hd-devops-k3s-cloudshell' -f "$KEY_PATH"
  chmod 0600 "$KEY_PATH"
  chmod 0644 "${KEY_PATH}.pub"
fi
chmod 0600 "$KEY_PATH"
chmod 0644 "${KEY_PATH}.pub"
if [[ ! -s "$KEY_PATH" ]]; then
  echo "BLOCKED: private key is missing: $KEY_PATH" >&2
  exit 24
fi
public_key="$(<"${KEY_PATH}.pub")"

echo 'This will create only the tagged hd-devops VPC, subnet, internet gateway, security group, key pair, launch template, EC2 instance and encrypted root volume in ap-southeast-1.'
echo 'The administrator-created hd-devops-k3s-node-role and hd-devops-k3s-node-profile must already exist; this stack does not create IAM resources.'
echo "Ubuntu image is pinned to ${UBUNTU_AMI_ID}; the script blocks if the template pin differs."
echo 'Inbound public access: TCP 80/443 only. SSH is reachable only through the authenticated SSM port-forward session. The stack and EC2 instance have termination protection.'
read -r -p 'Type CREATE hd-devops-k3s after reviewing the credit estimate: ' confirmation
if [[ "$confirmation" != 'CREATE hd-devops-k3s' ]]; then
  echo 'Cancelled; no AWS resources were created.'
  exit 0
fi

aws cloudformation create-stack \
  --region "$REGION" \
  --stack-name "$STACK" \
  --template-body "file://${TEMPLATE}" \
  --parameters \
    "ParameterKey=UbuntuAmiId,ParameterValue=${UBUNTU_AMI_ID}" \
    "ParameterKey=CloudShellPublicKey,ParameterValue=${public_key}" \
  --role-arn "$HD_DEVOPS_CFN_ROLE_ARN" \
  --resource-types \
    AWS::EC2::VPC AWS::EC2::Subnet AWS::EC2::InternetGateway AWS::EC2::VPCGatewayAttachment \
    AWS::EC2::RouteTable AWS::EC2::Route AWS::EC2::SubnetRouteTableAssociation \
    AWS::EC2::SecurityGroup AWS::EC2::KeyPair AWS::EC2::LaunchTemplate AWS::EC2::Instance \
  --enable-termination-protection \
  --disable-rollback \
  --tags Key=Project,Value=hd-devops Key=Environment,Value=evaluation Key=ManagedBy,Value=healthdastaan-devops >/dev/null
unset public_key

aws cloudformation wait stack-create-complete --region "$REGION" --stack-name "$STACK"
termination_protection="$(aws cloudformation describe-stacks --region "$REGION" --stack-name "$STACK" --query 'Stacks[0].EnableTerminationProtection' --output text)"
if [[ "$termination_protection" != True ]]; then
  echo 'BLOCKED: expected CloudFormation termination protection is not enabled.' >&2
  exit 25
fi
instance_id="$(aws cloudformation describe-stacks --region "$REGION" --stack-name "$STACK" --query "Stacks[0].Outputs[?OutputKey=='InstanceId'].OutputValue | [0]" --output text)"
public_ip="$(aws cloudformation describe-stacks --region "$REGION" --stack-name "$STACK" --query "Stacks[0].Outputs[?OutputKey=='PublicIp'].OutputValue | [0]" --output text)"
printf 'PASS CloudFormation stack created: %s\nInstance ID: %s\nPublic IPv4: %s\n' "$STACK" "$instance_id" "$public_ip"
echo 'Wait for SSM Online and K3s Ready before staging images or deploying workloads.'
