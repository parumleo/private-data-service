resource "random_id" "bucket_suffix" {
  byte_length = 5
}

resource "aws_s3_bucket" "business" {
  bucket        = "private-data-service-${random_id.bucket_suffix.hex}"
  force_destroy = false
  tags          = { Name = "private-data-business-files" }
}

resource "aws_s3_bucket_public_access_block" "business" {
  bucket                  = aws_s3_bucket.business.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_versioning" "business" {
  bucket = aws_s3_bucket.business.id
  versioning_configuration { status = "Enabled" }
}

resource "aws_kms_key" "business" {
  description             = "Training key for encrypted business objects"
  deletion_window_in_days = 7
  enable_key_rotation     = true

  # Root delegation enables authorized IAM identity policies to grant use.
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid       = "EnableAccountIAMPolicies"
      Effect    = "Allow"
      Principal = { AWS = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:root" }
      Action    = "kms:*"
      Resource  = "*"
    }]
  })
  tags = { Name = "private-data-business-key" }
}

resource "aws_kms_alias" "business" {
  name_prefix   = "alias/private-data-service-"
  target_key_id = aws_kms_key.business.key_id
}

# Test fixture A: SSE-S3 object; authorization needs S3 read permission.
resource "aws_s3_object" "status" {
  bucket                 = aws_s3_bucket.business.id
  key                    = "status/ready.txt"
  content                = "service=ready\nsource=training-fixture\n"
  content_type           = "text/plain"
  server_side_encryption = "AES256"
}

# Test fixture B: SSE-KMS object; reading also needs KMS decrypt permission.
resource "aws_s3_object" "report" {
  bucket                 = aws_s3_bucket.business.id
  key                    = "reports/monthly-summary.txt"
  content                = "dataset=example\nrecords=3\nclassification=test-only\n"
  content_type           = "text/plain"
  server_side_encryption = "aws:kms"
  kms_key_id             = aws_kms_key.business.arn
}
