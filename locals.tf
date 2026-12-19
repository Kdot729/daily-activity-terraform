locals {
  athena_workgroup_name = "${var.project_name}-workgroup"
  glue_database_name    = "${var.project_name}-db"
  glue_table_name       = "${var.project_name}-table"
  target_account_dependency = [
    aws_cloudformation_stack_instances.target
  ]
  athena_bucket_name                            = "${var.project_name}-queries-${var.target_account_id}"
  terraform_execution_role_arn                  = "arn:aws:iam::${var.target_account_id}:role/${var.terraform_directory}/${var.organization_role_name}"
  lakeformation_view_definer_select_permissions = aws_lakeformation_permissions.view_definer_select
  lakeformation_view_definer_database           = aws_lakeformation_permissions.view_definer_database
  daily_activity_catalog_database               = aws_glue_catalog_database.daily_activity
  daily_activity_catalog_database_name          = local.daily_activity_catalog_database.name
  daily_activity_lakeformation                  = aws_lakeformation_resource.daily_activity
  athena_execution                              = "arn:aws:iam::${var.target_account_id}:role/${var.athena_execution_role_name}"
  daily_activity_catalog_table                  = aws_glue_catalog_table.daily_activity
  daily_activity_catalog_table_name             = local.daily_activity_catalog_table.name
}
