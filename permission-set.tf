locals {
  athena_console_arn = aws_ssoadmin_permission_set.athena_console.arn
}

resource "aws_ssoadmin_permission_set" "athena_console" {
  provider = aws.administrator

  name             = var.athena_console_permission_set_name
  description      = "Allows Athena query execution and discovery of associated S3, Glue, Lake Formation, and IAM resources."
  instance_arn     = var.target_sso_instance_arn
  session_duration = "PT1H"
}

resource "aws_ssoadmin_managed_policy_attachment" "athena_billing_readonly" {
  provider = aws.administrator

  instance_arn       = var.target_sso_instance_arn
  permission_set_arn = local.athena_console_arn

  managed_policy_arn = "arn:aws:iam::aws:policy/AWSBillingReadOnlyAccess"
}

resource "aws_ssoadmin_customer_managed_policy_attachment" "athena_console" {
  provider = aws.administrator

  instance_arn       = var.target_sso_instance_arn
  permission_set_arn = local.athena_console_arn

  customer_managed_policy_reference {
    name = var.athena_managed_policy_name
    path = "/${var.athena_directory}/"
  }
}

resource "aws_ssoadmin_account_assignment" "athena_user" {
  provider = aws.administrator

  instance_arn       = var.target_sso_instance_arn
  permission_set_arn = local.athena_console_arn

  principal_id   = var.target_user_id
  principal_type = "USER"

  target_id   = var.target_account_id
  target_type = "AWS_ACCOUNT"

  depends_on = [
    aws_ssoadmin_customer_managed_policy_attachment.athena_console,
    aws_ssoadmin_managed_policy_attachment.athena_billing_readonly
  ]
}
