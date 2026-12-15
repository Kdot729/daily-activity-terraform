locals {
  parquet_path = abspath(
    "${path.module}/${var.parquet_file_path}"
  )
  daily_activity_bucket_id = aws_s3_bucket.daily_activity.id
}

resource "aws_s3_bucket" "daily_activity" {
  provider      = aws.target
  bucket        = local.data_bucket_name
  force_destroy = true

  depends_on = [local.target_account_dependency]
}

resource "aws_s3_bucket_public_access_block" "daily_activity" {
  provider = aws.target
  bucket   = local.daily_activity_bucket_id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true

  depends_on = [local.target_account_dependency]
}

resource "aws_s3_bucket_ownership_controls" "daily_activity" {
  provider = aws.target
  bucket   = local.daily_activity_bucket_id

  rule {
    object_ownership = "BucketOwnerEnforced"
  }

  depends_on = [local.target_account_dependency]
}

resource "aws_s3_object" "daily_activity" {
  provider = aws.target
  bucket   = local.daily_activity_bucket_id

  key = "${var.project_name}.parquet"

  source = local.parquet_path

  source_hash = filemd5(local.parquet_path)

  content_type = "application/vnd.apache.parquet"

  depends_on = [
    aws_s3_bucket_public_access_block.daily_activity,
  ]
}

resource "aws_s3_bucket" "athena_results" {
  provider      = aws.target
  bucket        = local.athena_bucket_name
  force_destroy = true

  depends_on = [local.target_account_dependency]
}

resource "aws_s3_bucket_public_access_block" "athena_results" {
  provider = aws.target
  bucket   = aws_s3_bucket.athena_results.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true

  depends_on = [local.target_account_dependency]
}

resource "aws_s3_bucket_ownership_controls" "athena_results" {
  provider = aws.target
  bucket   = aws_s3_bucket.athena_results.id

  rule {
    object_ownership = "BucketOwnerEnforced"
  }

  depends_on = [local.target_account_dependency]
}
