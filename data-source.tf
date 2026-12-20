data "aws_lakeformation_data_lake_settings" "current" {
  provider = aws.target
}

data "aws_iam_roles" "athena_console" {
  provider = aws.target

  name_regex = "^AWSReservedSSO_${var.athena_console_permission_set_name}_[0-9a-f]{16}$"

  depends_on = [
    aws_ssoadmin_account_assignment.athena_user
  ]
}

data "aws_iam_role" "lakeformation_data_access" {
  provider = aws.target

  name = var.lakeformation_data_access_role_name
}
