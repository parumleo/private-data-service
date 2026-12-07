# Private data service — infrastructure investigation starter

This repository contains a complete **training baseline** for a private EC2
application using S3 and KMS. Two access defects are deliberately present.
The deployed environment is real AWS infrastructure and **will incur charges**.

## Components

- One EC2 instance in a private subnet with **no public IPv4**, NAT or IGW.
- Three Systems Manager interface endpoints for remote management.
- One S3 gateway endpoint, two route tables and a subnet association.
- A private S3 bucket containing an SSE-S3 health file and an SSE-KMS report.
- A customer-managed KMS key and a restricted EC2 application role.

## Prerequisites

- An isolated AWS account and HCP Terraform workspace with AWS provider
  credentials (OIDC role preferred) and permission to create VPC, EC2, IAM,
  S3, VPC endpoints, and KMS resources.
- VCS-connected HCP Terraform workspace, manual Apply enabled, correct
  repository branch, Terraform Working Directory at the folder with `.tf` files.
- AWS Console access with permission to start Systems Manager sessions.
- Region supporting the `ssm`, `ssmmessages`, and `ec2messages` endpoints;
  default `ap-south-1` is intended for the fixture. Verify regional availability.
- EC2 SSM Agent available in the selected Amazon Linux 2023 AMI.

## Initial setup — before recording

1. Push these files to a **private** GitHub repository. Do not use a workspace
   that already manages another project.
2. Connect a new HCP Terraform VCS workspace to that repo and branch. Set
   auto-apply **off** and configure AWS credentials in HCP Workspace Variables.
   Do not put credentials in Terraform or GitHub source files.
3. Start the initial HCP run and review it. Confirm & Apply to create the
   starter baseline. This initial apply intentionally completes successfully.
4. In HCP Terraform Outputs, record `app_instance_id`, `bucket_name`, `region`,
   and `kms_key_arn`. Verify EC2 reports no public IP.
5. In AWS Console → Systems Manager → Session Manager, connect to the instance.
   SSM needs the interface endpoints; wait until the instance is managed.
6. On the instance, execute the test commands in the narration. Verify the
   S3 operation shows a connection failure. If it instead succeeds, inspect
   the actual route tables and chosen test environment.
7. Start recording only after the AWS resources are created and SSM works.

## Recording actions

- Inspect AWS evidence and the Terraform project in Zed.
- Change the selected `.tf` files based on the observed failures.
- Commit and push to the branch configured in HCP Terraform.
- HCP automatically starts a VCS run for each new commit when configured to
  do so. Review Plan and manually Confirm & Apply only when the plan is safe.
- Re-run the **same** S3 requests from EC2 to establish whether the repair works.
- Create `investigation-results.md` containing real measured observations.

## Helpful verification commands

In the SSM terminal on the instance (substitute real HCP output values):

```bash
export AWS_REGION=ap-south-1
export BUCKET=private-data-service-REPLACE
export AWS_MAX_ATTEMPTS=1
aws s3api list-objects-v2 --bucket "$BUCKET" --region "$AWS_REGION" --cli-connect-timeout 4 --cli-read-timeout 6
aws s3api get-object --bucket "$BUCKET" --key status/ready.txt /tmp/status.txt --region "$AWS_REGION" --cli-connect-timeout 4 --cli-read-timeout 6
aws s3api get-object --bucket "$BUCKET" --key reports/monthly-summary.txt /tmp/report.txt --region "$AWS_REGION" --cli-connect-timeout 4 --cli-read-timeout 6
```

**Cost and safety:** Three interface VPC endpoints, EC2, EBS, S3 and a KMS key
are billable. The S3 gateway endpoint has no hourly charge. Keep the session
short and use an approved sandbox. The lab's IAM and S3 permissions are
restricted, but an identity able to run `terraform apply` still has powerful
infrastructure permissions.

**Cleanup:** When finished, use the workspace's reviewed HCP Terraform
Destroy workflow in the disposable account. The S3 bucket is configured
`force_destroy = false`; remove its test object versions before destroying
if necessary. KMS keys enter scheduled deletion rather than being erased
immediately. Never delete an unrelated HCP workspace or production resources.

## Verification limitations

The source package was checked for completeness and shell syntax, but the
AWS environment was not deployed or live-tested here. Exact IAM/VPC endpoint
behavior must be confirmed in your account, and recorded results must reflect
observed console output. Some organization SCPs and provider permissions may
block provisioning independently of the intended application failures.
