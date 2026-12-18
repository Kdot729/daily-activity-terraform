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
    role_arn = local.terraform_execution_role_arn
  }


  default_tags {
    tags = {
      Project   = var.project_name
      ManagedBy = "Terraform"
    }
  }
}
