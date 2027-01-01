resource "aws_security_group" "alb" {
  name        = "dilamart-alb-sg"
  description = "Load balancer. The inbound rule is added in Episode 11."
  vpc_id      = aws_vpc.main.id
  tags        = { Name = "dilamart-alb-sg" }
}

resource "aws_security_group" "app" {
  name        = "dilamart-app-sg"
  description = "App containers. Reachable from the load balancer only."
  vpc_id      = aws_vpc.main.id
  tags        = { Name = "dilamart-app-sg" }
}

resource "aws_security_group" "db" {
  name        = "dilamart-db-sg"
  description = "Database. Reachable from the app only."
  vpc_id      = aws_vpc.main.id
  tags        = { Name = "dilamart-db-sg" }
}

resource "aws_vpc_security_group_ingress_rule" "app_from_alb" {
  security_group_id            = aws_security_group.app.id
  referenced_security_group_id = aws_security_group.alb.id
  ip_protocol                  = "tcp"
  from_port                    = 8000
  to_port                      = 8000
  description                  = "App port from the load balancer"
}

resource "aws_vpc_security_group_ingress_rule" "db_from_app" {
  security_group_id            = aws_security_group.db.id
  referenced_security_group_id = aws_security_group.app.id
  ip_protocol                  = "tcp"
  from_port                    = 5432
  to_port                      = 5432
  description                  = "PostgreSQL from the app"
}

# Terraform removes AWS's default allow-all outbound rule, so add it back
# for the load balancer and the app. Tighten later.
resource "aws_vpc_security_group_egress_rule" "alb_all" {
  security_group_id = aws_security_group.alb.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}

resource "aws_vpc_security_group_egress_rule" "app_all" {
  security_group_id = aws_security_group.app.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}
