output "vpc_id" {
  description = "作成したVPC ID"
  value       = aws_vpc.this.id
}

output "subnet_ids" {
  description = "サブネット名とIDの対応"
  value       = { for key, subnet in aws_subnet.this : key => subnet.id }
}

output "public_subnet_ids" {
  value = { for key, subnet in aws_subnet.this : key => subnet.id if var.subnets[key].type == "public" }
}

output "app_subnet_ids" {
  value = { for key, subnet in aws_subnet.this : key => subnet.id if var.subnets[key].type == "app" }
}

output "db_subnet_ids" {
  value = { for key, subnet in aws_subnet.this : key => subnet.id if var.subnets[key].type == "db" }
}
