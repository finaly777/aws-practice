locals {
  public_subnets = {
    for key, subnet in var.subnets : key => subnet
    if subnet.type == "public"
  }

  app_subnets = {
    for key, subnet in var.subnets : key => subnet
    if subnet.type == "app"
  }

  db_subnets = {
    for key, subnet in var.subnets : key => subnet
    if subnet.type == "db"
  }

  public_by_az = {
    for key, subnet in local.public_subnets : subnet.az => subnet
  }

  app_azs = toset([for subnet in values(local.app_subnets) : subnet.az])
  db_azs  = toset([for subnet in values(local.db_subnets) : subnet.az])

  app_route_table_ids = [for az in local.app_azs : aws_route_table.app[az].id]
  db_route_table_ids  = [for az in local.db_azs : aws_route_table.db[az].id]
}

resource "aws_vpc" "this" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name    = "${var.project}-${var.environment}-vpc"
    Project = var.project
    Env     = var.environment
  }
}

resource "aws_subnet" "this" {
  for_each = var.subnets

  vpc_id                  = aws_vpc.this.id
  cidr_block              = each.value.cidr
  availability_zone       = each.value.az
  map_public_ip_on_launch = each.value.type == "public"

  tags = {
    Name    = "${var.project}-${var.environment}-${each.key}"
    Project = var.project
    Env     = var.environment
    Type    = each.value.type
  }
}

resource "aws_internet_gateway" "this" {
  vpc_id = aws_vpc.this.id

  tags = {
    Name    = "${var.project}-${var.environment}-igw"
    Project = var.project
    Env     = var.environment
  }
}

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.this.id

  tags = {
    Name    = "${var.project}-${var.environment}-public-rt"
    Project = var.project
    Env     = var.environment
  }
}

resource "aws_route" "public_internet" {
  route_table_id         = aws_route_table.public.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.this.id
}

resource "aws_route_table" "app" {
  for_each = local.app_azs
  vpc_id   = aws_vpc.this.id

  tags = {
    Name    = "${var.project}-${var.environment}-app-${each.key}-rt"
    Project = var.project
    Env     = var.environment
  }
}

resource "aws_route_table" "db" {
  for_each = local.db_azs
  vpc_id   = aws_vpc.this.id

  tags = {
    Name    = "${var.project}-${var.environment}-db-${each.key}-rt"
    Project = var.project
    Env     = var.environment
  }
}

resource "aws_eip" "nat" {
  for_each = var.nat_enabled ? local.public_by_az : {}

  domain = "vpc"

  tags = {
    Name    = "${var.project}-${var.environment}-nat-${each.key}-eip"
    Project = var.project
    Env     = var.environment
  }
}

resource "aws_nat_gateway" "this" {
  for_each = var.nat_enabled ? local.public_by_az : {}

  allocation_id = aws_eip.nat[each.key].id
  subnet_id     = aws_subnet.this[one([for key, subnet in local.public_subnets : key if subnet.az == each.key])].id

  # AZごとのパブリックサブネットを指定
  tags = {
    Name    = "${var.project}-${var.environment}-nat-${each.key}"
    Project = var.project
    Env     = var.environment
  }

  depends_on = [aws_internet_gateway.this]
}

resource "aws_route" "app_nat" {
  for_each = var.nat_enabled ? local.app_subnets : {}

  route_table_id         = aws_route_table.app[each.value.az].id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = aws_nat_gateway.this[each.value.az].id
}

resource "aws_route_table_association" "this" {
  for_each = var.subnets

  subnet_id = aws_subnet.this[each.key].id
  route_table_id = (
    each.value.type == "public" ? aws_route_table.public.id :
    each.value.type == "app" ? aws_route_table.app[each.value.az].id :
    aws_route_table.db[each.value.az].id
  )
}

resource "aws_vpc_endpoint" "s3" {
  vpc_id            = aws_vpc.this.id
  service_name      = "com.amazonaws.${var.aws_region}.s3"
  vpc_endpoint_type = "Gateway"
  route_table_ids = concat(
    [aws_route_table.public.id],
    local.app_route_table_ids,
    local.db_route_table_ids
  )

  tags = {
    Name    = "${var.project}-${var.environment}-s3-endpoint"
    Project = var.project
    Env     = var.environment
  }
}

resource "aws_security_group" "vpc_endpoints" {
  name        = "${var.project}-${var.environment}-vpce-sg"
  description = "HTTPS from within the VPC to interface endpoints"
  vpc_id      = aws_vpc.this.id

  ingress {
    description = "HTTPS from VPC"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = [var.vpc_cidr]
  }

  egress = []

  tags = {
    Name    = "${var.project}-${var.environment}-vpce-sg"
    Project = var.project
    Env     = var.environment
  }
}

resource "aws_vpc_endpoint" "ecr_api" {
  vpc_id              = aws_vpc.this.id
  service_name        = "com.amazonaws.${var.aws_region}.ecr.api"
  vpc_endpoint_type   = "Interface"
  subnet_ids          = [for key, subnet in aws_subnet.this : subnet.id if var.subnets[key].type == "app"]
  security_group_ids  = [aws_security_group.vpc_endpoints.id]
  private_dns_enabled = true

  tags = {
    Name    = "${var.project}-${var.environment}-ecr-api-endpoint"
    Project = var.project
    Env     = var.environment
  }
}

resource "aws_vpc_endpoint" "ecr_dkr" {
  vpc_id              = aws_vpc.this.id
  service_name        = "com.amazonaws.${var.aws_region}.ecr.dkr"
  vpc_endpoint_type   = "Interface"
  subnet_ids          = [for key, subnet in aws_subnet.this : subnet.id if var.subnets[key].type == "app"]
  security_group_ids  = [aws_security_group.vpc_endpoints.id]
  private_dns_enabled = true

  tags = {
    Name    = "${var.project}-${var.environment}-ecr-dkr-endpoint"
    Project = var.project
    Env     = var.environment
  }
}
