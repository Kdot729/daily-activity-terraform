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

resource "aws_lakeformation_permissions" "view_definer_select" {
  provider = aws.target

  principal   = "arn:aws:iam::${var.target_account_id}:role/${var.athena_execution_role_name}"
  permissions = ["SELECT", "DESCRIBE"]

  permissions_with_grant_option = ["SELECT"]

  table {
    database_name = aws_glue_catalog_database.daily_activity.name
    name          = aws_glue_catalog_table.daily_activity.name
    catalog_id    = var.target_account_id
  }

  depends_on = [
    aws_glue_catalog_table.daily_activity,
    aws_lakeformation_resource.daily_activity
  ]
}

resource "aws_lakeformation_permissions" "view_definer_database" {
  provider = aws.target

  principal = "arn:aws:iam::${var.target_account_id}:role/${var.athena_execution_role_name}"

  permissions = [
    "DESCRIBE",
    "CREATE_TABLE"
  ]

  database {
    name       = aws_glue_catalog_database.daily_activity.name
    catalog_id = var.target_account_id
  }

  depends_on = [
    aws_glue_catalog_database.daily_activity,
    aws_lakeformation_data_lake_settings.target
  ]
}

resource "aws_lakeformation_permissions" "athena_view" {
  provider = aws.target

  principal = local.athena_user_arn

  permissions = [
    "DESCRIBE",
    "SELECT"
  ]

  table {
    database_name = aws_glue_catalog_database.daily_activity.name
    name          = aws_glue_catalog_table.activity_timestamps_view.name
    catalog_id    = var.target_account_id
  }

  depends_on = [
    aws_glue_catalog_table.activity_timestamps_view,
    aws_lakeformation_permissions.view_definer_select,
    aws_lakeformation_permissions.view_definer_database
  ]
}
