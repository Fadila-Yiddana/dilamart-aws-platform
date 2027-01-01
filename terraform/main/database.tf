resource "aws_db_subnet_group" "main" {
  count      = var.enable_database ? 1 : 0
  name       = "dilamart-db-subnets"
  subnet_ids = aws_subnet.data[*].id
  tags       = { Name = "dilamart-db-subnets" }
}

resource "aws_db_instance" "main" {
  count      = var.enable_database ? 1 : 0
  identifier = "dilamart-db"

  engine         = "postgres"
  instance_class = "db.t4g.micro"

  allocated_storage = 20
  storage_type      = "gp3"
  storage_encrypted = true

  db_name                     = "dilamart"
  username                    = "dilamart_admin"
  manage_master_user_password = true

  multi_az               = true
  db_subnet_group_name   = aws_db_subnet_group.main[0].name
  vpc_security_group_ids = [aws_security_group.db.id]
  publicly_accessible    = false

  backup_retention_period = 1
  skip_final_snapshot     = true
  deletion_protection     = false
  apply_immediately       = true

  tags = { Name = "dilamart-db" }
}
