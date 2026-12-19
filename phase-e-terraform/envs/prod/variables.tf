variable "aws_region" {
  description = "AWSリージョン"
  type        = string
  default     = "ap-northeast-1"
}

variable "project" {
  description = "共通タグ Project の値"
  type        = string
  default     = "training-aws-migration"
}

variable "environment" {
  description = "共通タグ Env の値"
  type        = string
  default     = "prod"
}

variable "vpc_cidr" {
  description = "VPCのCIDR。HQの10.0.0.0/16と重複させない"
  type        = string
}

variable "subnets" {
  description = "サブネット定義"
  type = map(object({
    cidr = string
    az   = string
    type = string
  }))

  validation {
    condition = alltrue([
      for subnet in values(var.subnets) :
      contains(["public", "app", "db"], subnet.type)
    ])
    error_message = "サブネットのtypeはpublic、app、dbのいずれかにしてください。"
  }
}

variable "nat_enabled" {
  description = "NAT Gatewayを作成するか"
  type        = bool
  default     = true
}

variable "payment_provider_cidrs" {
  description = "決済事業者の接続先CIDR。実際の接続先情報を確認して設定する"
  type        = list(string)
  default     = []
}
