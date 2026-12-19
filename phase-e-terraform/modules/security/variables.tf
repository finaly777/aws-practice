variable "project" {
  type = string
}

variable "environment" {
  type = string
}

variable "vpc_id" {
  description = "networkモジュールから受け取るVPC ID"
  type        = string
}

variable "vpc_cidr" {
  description = "VPC CIDR（現時点では設計情報として受け取る）"
  type        = string
}

variable "payment_provider_cidrs" {
  description = "決済事業者の接続先CIDR。実IP確認後に送信ルールを絞り込む"
  type        = list(string)
  default     = []
}
