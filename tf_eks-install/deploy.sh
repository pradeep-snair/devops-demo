#!/usr/bin/env bash
# Creates the Terraform state backend (S3 + DynamoDB), then the EKS cluster.
# Applies without asking for confirmation. Stops at the first error.
set -euo pipefail

# Folder containing this script, so it can be run from anywhere
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKEND="$ROOT/backend"

# --fresh: delete local state files first. Only use this after the AWS
# resources are already gone, otherwise Terraform tries to create them again.
if [[ "${1:-}" == "--fresh" ]]; then
  echo "==> Removing local state files"
  (cd "$ROOT" && rm -f backend/terraform.tfstate terraform.tfstate terraform.tfstate.backup)
fi

echo "==> Backend: init, plan, apply"
terraform -chdir="$BACKEND" init -reconfigure
terraform -chdir="$BACKEND" plan
terraform -chdir="$BACKEND" apply -auto-approve

echo "==> EKS: init, plan, apply"
terraform -chdir="$ROOT" init
terraform -chdir="$ROOT" plan
terraform -chdir="$ROOT" apply -auto-approve

echo "==> Done"
