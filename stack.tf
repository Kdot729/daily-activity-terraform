locals {
  stack_set_name   = "organization-role"
  data_bucket_name = "${var.project_name}-data"
}

resource "aws_cloudformation_stack_set" "organization_role" {
  provider = aws.administrator

  name             = local.stack_set_name
  permission_model = "SERVICE_MANAGED"

  template_body = file(
    "${path.module}/template.yaml"
  )

  capabilities = ["CAPABILITY_NAMED_IAM"]

  parameters = {
    AdministratorAccountId  = var.administrator_account_id
    AdministratorRoleArn    = var.administrator_role_arn
    DataBucketName          = local.data_bucket_name
    AthenaResultsBucketName = local.athena_bucket_name
    AthenaWorkgroupName     = local.athena_workgroup_name
    GlueDatabaseName        = local.glue_database_name
    GlueTableName           = local.glue_table_name
    AthenaDirectory         = var.athena_directory
    TerraformDirectory      = var.terraform_directory
    AthenaManagedPolicyName = var.athena_managed_policy_name
    OrganizationRoleName    = var.organization_role_name
  }

  auto_deployment {
    enabled = false
  }
}

resource "aws_cloudformation_stack_instances" "target" {
  provider = aws.administrator

  stack_set_name = local.stack_set_name

  deployment_targets {
    organizational_unit_ids = [
      var.organization_root_id
    ]

    accounts = [
      var.target_account_id
    ]

    account_filter_type = "INTERSECTION"
  }

  regions = [var.aws_region]
}
