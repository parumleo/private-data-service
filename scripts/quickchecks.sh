#!/usr/bin/env bash
set -euo pipefail
if [[ $# -ne 2 ]]; then
  echo "Usage: $0 <bucket-name> <aws-region>" >&2
  exit 2
fi
BUCKET="$1"
REGION="$2"
export AWS_MAX_ATTEMPTS=1
printf '\n[1] S3 bucket list\n'
aws s3api list-objects-v2 --bucket "$BUCKET" --max-items 5 --region "$REGION" --cli-connect-timeout 4 --cli-read-timeout 6 || true
printf '\n[2] Standard encrypted file\n'
aws s3api get-object --bucket "$BUCKET" --key status/ready.txt /tmp/private-status.txt --region "$REGION" --cli-connect-timeout 4 --cli-read-timeout 6 || true
if [[ -f /tmp/private-status.txt ]]; then cat /tmp/private-status.txt; fi
printf '\n[3] KMS-encrypted business file\n'
aws s3api get-object --bucket "$BUCKET" --key reports/monthly-summary.txt /tmp/private-report.txt --region "$REGION" --cli-connect-timeout 4 --cli-read-timeout 6 || true
if [[ -f /tmp/private-report.txt ]]; then cat /tmp/private-report.txt; fi
