locals {
  athena_user_arn = one(data.aws_iam_roles.athena_console.arns)
}

resource "aws_lakeformation_data_lake_settings" "target" {
  provider = aws.target

  admins = distinct(concat(
    tolist(data.aws_lakeformation_data_lake_settings.current.admins),
    [local.terraform_execution_role_arn]
  ))

  parameters = {
    CROSS_ACCOUNT_VERSION = "3"
  }
}

resource "aws_lakeformation_resource" "daily_activity" {
  provider = aws.target

  arn                     = aws_s3_bucket.daily_activity.arn
  use_service_linked_role = true
}

resource "aws_lakeformation_permissions" "athena_database" {
  provider = aws.target

  principal   = local.athena_user_arn
  permissions = ["DESCRIBE"]

  database {
    name = aws_glue_catalog_database.daily_activity.name
  }
}

resource "aws_lakeformation_permissions" "athena_table" {
  provider = aws.target

  principal   = local.athena_user_arn
  permissions = ["DESCRIBE", "SELECT"]

  table {
    database_name = aws_glue_catalog_database.daily_activity.name
    name          = aws_glue_catalog_table.daily_activity.name
  }
}
