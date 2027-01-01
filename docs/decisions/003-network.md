# 003: Network

## Decision
One VPC (10.0.0.0/16) in us-east-1 across two availability zones, chosen by zone ID. Six subnets: public, app and data in each zone. NAT gateway count is a switch (0, 1 or 2), default 0.

## Why
- Only the public subnets route to the internet gateway.
- App subnets reach the internet only through a NAT gateway, which costs money, so it stays off until the app needs it.
- Data subnets have no route out at all.
- Zone use1-az3 is skipped because CloudFront VPC origins do not support it.
- Zone IDs are used because zone names differ between accounts.

## Rejected
- Paid interface endpoints instead of a NAT: my rough estimate is more expensive per day than one NAT.
- A separate network ACL design: the default network ACL is kept. Security groups come in Episode 7.

## Result
19 resources created, none of them paid. All tagged Project = DilaMart and Owner = Fadila.
