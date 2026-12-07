terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
  }
}

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Project     = "private-data-service"
      Environment = "training-sandbox"
      ManagedBy   = "terraform"
    }
  }
}

terraform {
  cloud {
    organization = "example-org-2d7f21"

    workspaces {
      name = "private-data-service"
    }
  }
}
