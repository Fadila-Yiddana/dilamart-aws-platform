output "vpc_id" {
  value = aws_vpc.main.id
}

output "az_ids" {
  value = slice(data.aws_availability_zones.available.zone_ids, 0, 2)
}
