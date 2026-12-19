output "alb_security_group_id" {
  value       = aws_security_group.alb.id
  description = "ALBに関連付けるセキュリティグループID"
}

output "app_security_group_id" {
  value       = aws_security_group.app.id
  description = "ECSタスクに関連付けるセキュリティグループID"
}

output "db_security_group_id" {
  value       = aws_security_group.db.id
  description = "RDSに関連付けるセキュリティグループID"
}
