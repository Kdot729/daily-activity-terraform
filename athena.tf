resource "aws_athena_workgroup" "daily_activity" {
  provider    = aws.target
  name        = local.athena_workgroup_name
  description = "Workgroup for activity queries"

  configuration {
    enforce_workgroup_configuration = true

    result_configuration {
      output_location = "s3://${aws_s3_bucket.athena_results.bucket}/"

    }
  }

  depends_on = [
    aws_s3_bucket_public_access_block.athena_results,
    local.target_account_dependency
  ]

  force_destroy = true
}
