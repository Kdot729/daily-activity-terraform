resource "aws_athena_workgroup" "daily_activity" {
  provider    = aws.target
  name        = local.athena_workgroup_name
  description = "Workgroup for activity queries"

  configuration {
    enforce_workgroup_configuration = true

    result_configuration {
      output_location = "s3://${local.athena_bucket_name}/"

    }
  }

  depends_on = [
    aws_s3_bucket_public_access_block.athena_results,
    local.target_account_dependency
  ]
}
