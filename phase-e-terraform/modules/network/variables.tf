variable "project" {
  type = string
}

variable "environment" {
  type = string
}

variable "aws_region" {
  description = "VPC Endpointのサービス名に使用するリージョン"
  type        = string
  default     = "ap-northeast-1"
}

variable "vpc_cidr" {
  type = string
}

variable "subnets" {
  type = map(object({
    cidr = string
    az   = string
    type = string
  }))
}

variable "nat_enabled" {
  type    = bool
  default = true
}
