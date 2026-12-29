#!/usr/bin/env bash
set -euo pipefail

# One-time bootstrap script for an encrypted AWS S3 + DynamoDB Terraform remote state backend.
# Compatible with macOS, Linux, and Windows (Git Bash / WSL).

REGION="ap-southeast-1"
BUCKET_NAME=""
DYNAMO_TABLE=""

usage() {
  cat <<'EOF'
Usage: ./scripts/bootstrap-aws-backend.sh -b <bucket-name> -t <dynamodb-table> [-r <aws-region>]

Options:
  -b, --bucket   Globally unique S3 bucket name for Terraform state (required)
  -t, --table    DynamoDB table name for state locking (required)
  -r, --region   AWS region (default: ap-southeast-1)
  -h, --help     Show this help message

Example:
  ./scripts/bootstrap-aws-backend.sh \
    --bucket your-org-terraform-state \
    --table your-org-terraform-locks \
    --region ap-southeast-1
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    -b|--bucket)
      BUCKET_NAME="${2:-}"
      shift 2
      ;;
    -t|--table)
      DYNAMO_TABLE="${2:-}"
      shift 2
      ;;
    -r|--region)
      REGION="${2:-}"
      shift 2
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Error: Unknown argument '$1'" >&2
      usage >&2
      exit 1
      ;;
  esac
done

if [[ -z "$BUCKET_NAME" || -z "$DYNAMO_TABLE" ]]; then
  echo "Error: --bucket and --table are required." >&2
  usage >&2
  exit 1
fi

if ! command -v aws >/dev/null 2>&1; then
  echo "Error: AWS CLI ('aws') is required but was not found in PATH." >&2
  exit 1
fi

echo "==> Creating S3 bucket '${BUCKET_NAME}' in '${REGION}'..."
# us-east-1 does not accept LocationConstraint in the S3 CreateBucket API
if [[ "$REGION" == "us-east-1" ]]; then
  aws s3api create-bucket \
    --bucket "$BUCKET_NAME" \
    --region "$REGION" >/dev/null
else
  aws s3api create-bucket \
    --bucket "$BUCKET_NAME" \
    --region "$REGION" \
    --create-bucket-configuration "LocationConstraint=${REGION}" >/dev/null
fi

echo "==> Enabling S3 bucket versioning..."
aws s3api put-bucket-versioning \
  --bucket "$BUCKET_NAME" \
  --versioning-configuration Status=Enabled

echo "==> Enabling AES-256 server-side encryption..."
aws s3api put-bucket-encryption \
  --bucket "$BUCKET_NAME" \
  --server-side-encryption-configuration '{"Rules":[{"ApplyServerSideEncryptionByDefault":{"SSEAlgorithm":"AES256"}}]}'

echo "==> Enforcing S3 Public Access Block..."
aws s3api put-public-access-block \
  --bucket "$BUCKET_NAME" \
  --public-access-block-configuration \
    BlockPublicAcls=true,IgnorePublicAcls=true,BlockPublicPolicy=true,RestrictPublicBuckets=true

echo "==> Creating DynamoDB lock table '${DYNAMO_TABLE}'..."
aws dynamodb create-table \
  --table-name "$DYNAMO_TABLE" \
  --attribute-definitions AttributeName=LockID,AttributeType=S \
  --key-schema AttributeName=LockID,KeyType=HASH \
  --billing-mode PAY_PER_REQUEST \
  --region "$REGION" >/dev/null

cat <<EOF

Done! Configure environments/<staging|production>/backend.hcl with:
  bucket         = "${BUCKET_NAME}"
  key            = "staging/terraform.tfstate"
  region         = "${REGION}"
  dynamodb_table = "${DYNAMO_TABLE}"
  encrypt        = true
EOF
