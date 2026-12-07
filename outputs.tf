output "region" {
  value = var.aws_region
}

output "app_instance_id" {
  value = aws_instance.application.id
}

output "app_private_ip" {
  value = aws_instance.application.private_ip
}

output "bucket_name" {
  value = aws_s3_bucket.business.bucket
}

output "kms_key_arn" {
  value = aws_kms_key.business.arn
}

output "application_private_route_table_id" {
  value = aws_route_table.application.id
}

output "maintenance_route_table_id" {
  value = aws_route_table.maintenance.id
}

output "s3_gateway_endpoint_id" {
  value = aws_vpc_endpoint.s3.id
}
