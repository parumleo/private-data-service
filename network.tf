data "aws_availability_zones" "available" {
  state = "available"
}

data "aws_region" "current" {}

resource "aws_vpc" "application" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true
  tags = { Name = "private-data-vpc" }
}

resource "aws_subnet" "application" {
  vpc_id                  = aws_vpc.application.id
  cidr_block              = var.subnet_cidr
  availability_zone       = data.aws_availability_zones.available.names[0]
  map_public_ip_on_launch = false
  tags = { Name = "private-data-subnet" }
}

resource "aws_route_table" "application" {
  vpc_id = aws_vpc.application.id
  tags   = { Name = "application-private-routes" }
}

resource "aws_route_table_association" "application" {
  subnet_id      = aws_subnet.application.id
  route_table_id = aws_route_table.application.id
}

# A second route table already exists from an earlier configuration change.
# It is intentionally not associated with the application subnet.
resource "aws_route_table" "maintenance" {
  vpc_id = aws_vpc.application.id
  tags   = { Name = "maintenance-routes" }
}

resource "aws_security_group" "application" {
  name_prefix = "private-data-instance-"
  description = "No inbound application ports; outbound HTTPS for AWS services"
  vpc_id      = aws_vpc.application.id

  egress {
    description = "HTTPS to VPC endpoints and S3 through VPC routing"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = { Name = "private-data-instance-sg" }
}

resource "aws_security_group" "interface_endpoints" {
  name_prefix = "private-data-endpoints-"
  description = "Systems Manager HTTPS from the application instance only"
  vpc_id      = aws_vpc.application.id

  ingress {
    description     = "HTTPS from private instance"
    from_port       = 443
    to_port         = 443
    protocol        = "tcp"
    security_groups = [aws_security_group.application.id]
  }

  tags = { Name = "private-data-ssm-endpoints-sg" }
}

# Interface VPC endpoints keep Systems Manager available without NAT or public IPs.
resource "aws_vpc_endpoint" "ssm" {
  for_each            = toset(["ssm", "ssmmessages", "ec2messages"])
  vpc_id              = aws_vpc.application.id
  service_name        = "com.amazonaws.${data.aws_region.current.name}.${each.value}"
  vpc_endpoint_type   = "Interface"
  private_dns_enabled = true
  subnet_ids          = [aws_subnet.application.id]
  security_group_ids  = [aws_security_group.interface_endpoints.id]
  tags                = { Name = "private-data-${each.value}" }
}

# Current S3 endpoint exists but the application subnet uses a different table.
# Inspect actual subnet-to-route-table association before changing this.
resource "aws_vpc_endpoint" "s3" {
  vpc_id            = aws_vpc.application.id
  service_name      = "com.amazonaws.${data.aws_region.current.name}.s3"
  vpc_endpoint_type = "Gateway"
  route_table_ids   = [aws_route_table.maintenance.id]

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid       = "BucketReadOnly"
      Effect    = "Allow"
      Principal = "*"
      Action    = ["s3:ListBucket", "s3:GetObject"]
      Resource  = [aws_s3_bucket.business.arn, "${aws_s3_bucket.business.arn}/*"]
    }]
  })

  tags = { Name = "private-data-s3-gateway" }
}
