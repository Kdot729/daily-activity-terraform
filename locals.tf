locals {
  athena_workgroup_name = "${var.project_name}-workgroup"
  glue_database_name    = "${var.project_name}-db"
  glue_table_name       = "${var.project_name}-table"
  target_account_dependency = [
    aws_cloudformation_stack_instances.target
  ]
  athena_bucket_name           = "${var.project_name}-queries-${var.target_account_id}"
  terraform_execution_role_arn = "arn:aws:iam::${var.target_account_id}:role/${var.terraform_directory}/${var.organization_role_name}"
}
