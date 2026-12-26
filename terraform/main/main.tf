terraform {
  required_version = ">= 1.11"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"
  default_tags {
    tags = { Project = "DilaMart", Owner = "Fadila" }
  }
}

# A harmless placeholder so the state file has something in it. It costs nothing.
resource "terraform_data" "foundation" {
  input = "DilaMart foundations"
}