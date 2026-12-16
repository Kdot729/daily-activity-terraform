terraform {
  required_version = ">= 1.6.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }

    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
  }
}

provider "aws" {
  alias   = "administrator"
  region  = var.aws_region
  profile = "administrator"
}

provider "aws" {
  alias   = "target"
  region  = var.aws_region
  profile = "administrator"

  assume_role {
    role_arn = "arn:aws:iam::${var.target_account_id}:role/${var.terraform_directory}/${var.organization_role_name}"
  }


  default_tags {
    tags = {
      Project   = var.project_name
      ManagedBy = "Terraform"
    }
  }
}
