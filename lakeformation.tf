locals {
  athena_user_arn                        = one(data.aws_iam_roles.athena_console.arns)
  activity_timestamps_view_catalog_table = aws_glue_catalog_table.activity_timestamps_view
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
  role_arn                = data.aws_iam_role.lakeformation_data_access.arn
  use_service_linked_role = false
}

resource "aws_lakeformation_permissions" "athena_database" {
  provider = aws.target

  principal   = local.athena_user_arn
  permissions = ["DESCRIBE"]

  database {
    name = local.daily_activity_catalog_database_name
  }
}

resource "aws_lakeformation_permissions" "athena_table" {
  provider = aws.target

  principal   = local.athena_user_arn
  permissions = ["DESCRIBE", "SELECT"]

  table {
    database_name = local.daily_activity_catalog_database_name
    name          = local.daily_activity_catalog_table_name
  }
}

resource "aws_lakeformation_permissions" "athena_view" {
  provider = aws.target

  principal = local.athena_user_arn

  permissions = [
    "DESCRIBE",
    "SELECT"
  ]

  table {
    database_name = local.daily_activity_catalog_database_name
    name          = local.activity_timestamps_view_catalog_table.name
    catalog_id    = var.target_account_id
  }

  depends_on = [
    local.activity_timestamps_view_catalog_table,
    local.lakeformation_view_definer_select_permissions,
    local.lakeformation_view_definer_database
  ]
}

resource "aws_lakeformation_permissions" "view_definer_select" {
  provider = aws.target

  principal   = local.athena_execution
  permissions = ["SELECT", "DESCRIBE"]

  permissions_with_grant_option = ["SELECT"]

  table {
    database_name = local.daily_activity_catalog_database_name
    name          = local.daily_activity_catalog_table_name
    catalog_id    = var.target_account_id
  }

  depends_on = [
    local.daily_activity_catalog_database,
    aws_lakeformation_resource.daily_activity
  ]
}

resource "aws_lakeformation_permissions" "view_definer_database" {
  provider = aws.target

  principal = local.athena_execution

  permissions = [
    "DESCRIBE",
    "CREATE_TABLE"
  ]

  database {
    name       = local.daily_activity_catalog_database_name
    catalog_id = var.target_account_id
  }

  depends_on = [
    local.daily_activity_catalog_database,
    aws_lakeformation_data_lake_settings.target
  ]
}
