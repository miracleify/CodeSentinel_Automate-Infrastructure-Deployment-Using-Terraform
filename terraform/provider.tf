terraform {
  required_version = ">= 1.5.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

# Use env creds (AWS_ACCESS_KEY_ID/SECRET) or a named profile
provider "aws" {
  region  = var.aws_region
  profile = var.aws_profile
}
