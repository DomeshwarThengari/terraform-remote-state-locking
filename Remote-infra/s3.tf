resource "aws_s3_bucket" "remote-s3" {
  bucket = "my-test-bucket-for-remote-infra"

  tags = {
    Name        = "my-test-bucket-for-remote-infra"
    Environment = "Dev"
  }
}

# Enable S3 Versioning to allow recovery of older state file versions
resource "aws_s3_bucket_versioning" "remote-s3-versioning" {
  bucket = aws_s3_bucket.remote-s3.id
  versioning_configuration {
    status = "Enabled"
  }
}

# Enable Server-Side Encryption (SSE) to protect sensitive data at rest
resource "aws_s3_bucket_server_side_encryption_configuration" "remote-s3-encryption" {
  bucket = aws_s3_bucket.remote-s3.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

# Block all public access to the state bucket
resource "aws_s3_bucket_public_access_block" "remote-s3-public-block" {
  bucket                  = aws_s3_bucket.remote-s3.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}