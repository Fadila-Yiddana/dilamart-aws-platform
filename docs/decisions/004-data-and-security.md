# 004: Database and security groups

Status: accepted

What: RDS PostgreSQL as a Multi-AZ instance in the private data subnets, encrypted, with no public address. The password is created and stored by Secrets Manager. Three security groups chain the layers: load balancer, app, database.

Why: Multi-AZ gives a standby copy for failover. A managed password keeps credentials out of code and out of the state. Chained groups let each layer talk only to the layer before it.

Trade-offs: Multi-AZ costs about US$0.93 a day (rough), so the database sits behind the enable_database switch and is destroyed after each session. Final snapshot skipped while building. Known limitation: the app uses the managed master secret; a separate least-privilege database user is future work. Failover and restore targets are not yet tested.

## Result
Database created, checked and switched off again. Security groups stay (they are free). Episode 8 packs the app in Docker.
