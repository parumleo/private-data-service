variable "aws_region" {
  description = "AWS region for this isolated test environment."
  type        = string
  default     = "ap-south-1"
}

variable "instance_type" {
  description = "Small instance type for the test EC2 host."
  type        = string
  default     = "t3.micro"
}

variable "vpc_cidr" {
  description = "CIDR range for the isolated application VPC."
  type        = string
  default     = "10.84.0.0/16"
}

variable "subnet_cidr" {
  description = "Private subnet with no route to an internet gateway or NAT."
  type        = string
  default     = "10.84.10.0/24"
}
