variable "target_sso_instance_arn" {
  description = "ARN of the IAM Identity Center instance where the permission set will be created or managed."
  type        = string
}

variable "aws_region" {
  description = "AWS region where the Terraform-managed resources will be deployed."
  type        = string
}

variable "project_name" {
  description = "Name of the project used to identify and organize related AWS resources."
  type        = string
}

variable "parquet_file_path" {
  description = "Path to the Parquet file containing the configuration or data to be processed, relative to the Terraform module directory."
  type        = string
}

variable "target_account_id" {
  description = "AWS account ID where the permission set will be assigned."
  type        = string
}

variable "target_user_id" {
  description = "IAM Identity Center user ID that will receive the permission set assignment."
  type        = string
}

variable "administrator_account_id" {
  description = "AWS account ID of the administrator account responsible for managing the organization and granting access."
  type        = string
}

variable "administrator_role_arn" {
  description = "ARN of the IAM role assumed to perform administrative operations in the administrator account."
  type        = string
}

variable "organization_root_id" {
  description = "ID of the AWS Organizations root where organization-level operations or policies will be applied."
  type        = string
}

variable "athena_directory" {
  description = "IAM policy path prefix used to locate the customer-managed Athena policy in the target AWS account."
  type        = string
}

variable "terraform_directory" {
  description = "IAM role path prefix used to construct the ARN of the role Terraform assumes in the target AWS account."
  type        = string
}

variable "athena_managed_policy_name" {
  description = "Name of the IAM managed policy associated with granting access to Amazon Athena resources."
  type        = string
}

variable "organization_role_name" {
  description = "Name of the IAM role used to perform operations within the AWS Organization."
  type        = string
}

variable "athena_console_permission_set_name" {
  description = "Name of the IAM Identity Center permission set for read-only Athena query access."
  type        = string
}

variable "athena_execution_role_name" {
  description = "IAM role used as the Athena Data Catalog view definer."
  type        = string
}

variable "athena_view_validation_connection_name" {
  description = "Name of the Athena data source connection used to validate views."
  type        = string
}

variable "lakeformation_data_access_role_name" {
  description = "Name of the IAM role used by Lake Formation to access registered data locations."
  type        = string
}
