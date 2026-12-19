terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Project = var.project
      Env     = var.environment
    }
  }
}

module "network" {
  source = "../../modules/network"

  project     = var.project
  environment = var.environment
  aws_region  = var.aws_region
  vpc_cidr    = var.vpc_cidr
  subnets     = var.subnets
  nat_enabled = var.nat_enabled
}

module "security" {
  source = "../../modules/security"

  project                = var.project
  environment            = var.environment
  vpc_id                 = module.network.vpc_id
  vpc_cidr               = var.vpc_cidr
  payment_provider_cidrs = var.payment_provider_cidrs
}
