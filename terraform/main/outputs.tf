output "vpc_id" {
  value = aws_vpc.main.id
}

output "az_ids" {
  value = slice(data.aws_availability_zones.available.zone_ids, 0, 2)
}

output "db_secret_arn" {
  value = try(aws_db_instance.main[0].master_user_secret[0].secret_arn, null)
}

output "ecr_repository_url" {
  value = aws_ecr_repository.app.repository_url
}
