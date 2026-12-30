#!/usr/bin/env bash
# Checks the module without an AWS account. Needs Terraform and Docker.
#
# 1. fmt, init, validate and plan with fake credentials.
# 2. Applies to a local mock of the AWS API (moto), then re-plans. Without
#    state every plan is all creates, so a replacement could never show up.
#
# Works on a temporary copy; your module folder and state are not touched.
set -euo pipefail

MOTO_IMAGE="motoserver/moto@sha256:9d6a02f85c40484818cece7a5f54cb27ca4a5eabcfe395c8da1462dcd4997219"
MOTO_AMI="ami-03cf127a" # the mock only accepts AMIs from its own list

REPO="$(cd "$(dirname "$0")/../.." && pwd)"
WORK="$(mktemp -d)"
MOTO=""

cleanup() {
  if [ -n "$MOTO" ]; then docker rm -f "$MOTO" >/dev/null 2>&1 || true; fi
  rm -rf "$WORK"
}
trap cleanup EXIT

step() { printf '\n==> %s\n' "$*"; }
fail() { printf 'FAIL: %s\n' "$*" >&2; exit 1; }

# Fake credentials only, so nothing here can reach a real account.
unset AWS_PROFILE AWS_SESSION_TOKEN AWS_ENDPOINT_URL AWS_ENDPOINT_URL_EC2
export AWS_ACCESS_KEY_ID=fake AWS_SECRET_ACCESS_KEY=fake
export AWS_CONFIG_FILE=/dev/null AWS_SHARED_CREDENTIALS_FILE=/dev/null
export TF_IN_AUTOMATION=1 TF_INPUT=0
export TF_VAR_ssh_allowed_cidr=203.0.113.10/32

mkdir -p "$WORK/intern-task-terraform/terraform"
cp -R "$REPO/intern-task-app" "$WORK/"
(cd "$REPO/intern-task-terraform/terraform" && cp -R ./*.tf .terraform.lock.hcl templates \
  "$WORK/intern-task-terraform/terraform/")
cd "$WORK/intern-task-terraform/terraform"

plan() { terraform plan -no-color -lock=false "$@" >"$WORK/plan.txt" 2>&1 || { cat "$WORK/plan.txt"; fail "plan failed"; }; }
summary() { grep -E '^Plan:|^No changes|will be (created|updated|destroyed)|must be replaced|forces replacement' "$WORK/plan.txt" || true; }

step "fmt"
terraform fmt -check -recursive -diff
step "init"
terraform init -lockfile=readonly -no-color >"$WORK/init.txt" 2>&1 || { cat "$WORK/init.txt"; fail "init failed"; }
echo "ok"
step "validate"
terraform validate -no-color
step "plan from scratch"
plan
summary

step "SSH CIDR is required and cannot be open to the world"
if (unset TF_VAR_ssh_allowed_cidr; terraform plan -no-color -lock=false) >/dev/null 2>&1; then
  fail "plan worked without ssh_allowed_cidr"
fi
if terraform plan -no-color -lock=false -var ssh_allowed_cidr=0.0.0.0/0 >/dev/null 2>&1; then
  fail "plan accepted 0.0.0.0/0"
fi
echo "ok"

step "apply to the mock AWS API"
MOTO="$(docker run -d -p 127.0.0.1::5000 "$MOTO_IMAGE")"
AWS_ENDPOINT_URL="http://$(docker port "$MOTO" 5000/tcp | head -1)"
export AWS_ENDPOINT_URL TF_VAR_ami_id="$MOTO_AMI"
for _ in $(seq 1 30); do
  curl -fs -o /dev/null "$AWS_ENDPOINT_URL/moto-api/" && break
  sleep 1
done
terraform apply -auto-approve -no-color >"$WORK/apply.txt" 2>&1 || { cat "$WORK/apply.txt"; fail "apply failed"; }
grep '^Apply complete' "$WORK/apply.txt"

step "re-plan with nothing changed"
plan
summary
grep -q '^No changes' "$WORK/plan.txt" || fail "expected no changes"

step "re-plan with changed user data (admin_user)"
plan -var admin_user=someone-else
summary
grep -q '^No changes' "$WORK/plan.txt" || fail "a user data change affects the instance"

step "re-plan with an unrelated change (security group tag)"
cat >check_override.tf <<'EOF'
resource "aws_security_group" "app" {
  tags = { Name = "renamed" }
}
EOF
plan
summary
grep -q 'aws_security_group.app will be updated in-place' "$WORK/plan.txt" || fail "the unrelated change is missing"
if grep -q '# aws_instance.app ' "$WORK/plan.txt"; then fail "an unrelated change affects the instance"; fi

step "control: with the fix disabled, the same check must see a replacement"
cat >check_override.tf <<'EOF'
resource "aws_instance" "app" {
  user_data_replace_on_change = true
}
EOF
# Override files cannot empty ignore_changes, so remove it from the copy.
grep -v 'ignore_changes = \[user_data\]' compute.tf >"$WORK/compute.tf"
cmp -s "$WORK/compute.tf" compute.tf && fail "the control did not disable the fix"
cp "$WORK/compute.tf" compute.tf
plan -var admin_user=someone-else
summary
grep -q 'aws_instance.app must be replaced' "$WORK/plan.txt" || fail "the control did not show a replacement"

step "PASS"
