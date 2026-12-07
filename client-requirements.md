# Client requirements — private business file access

The private EC2 application is running, but business-file requests are inconsistent:
some requests fail to connect while others return an AWS access error.
The objects exist in the business S3 bucket and the application host is reachable
through the approved management channel.

## Required outcome

- The same running EC2 instance must read both `status/ready.txt` and
  `reports/monthly-summary.txt` from the business bucket.
- Do not assign a public IP address to EC2 or introduce an internet gateway,
  NAT gateway, or public inbound access.
- Retain the existing EC2 ID, bucket, and customer-managed KMS key.
- Keep read permissions confined to this bucket and the specific KMS key;
  do not grant blanket `s3:*`, `kms:*`, or administrator access to EC2.
- Preserve encryption of the monthly report object.
- Verify by making requests from the application instance, not only from
  an engineer laptop or the HCP Terraform worker.
- Avoid unintended infrastructure replacement in the HCP Terraform plan.

This project contains synthetic test data only. Follow AWS cost and cleanup
procedures for an isolated account; no production data is required.
