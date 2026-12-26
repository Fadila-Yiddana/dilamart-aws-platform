# 002: Terraform state in S3

Status: accepted

What: Terraform keeps its state in a private S3 bucket with versioning, encryption and `use_lockfile`.

Why: state is the record of what Terraform built. Keeping it in one safe place protects it from loss and stops two runs from changing it at once.

Trade-off: the bucket must exist before Terraform can use it, so it is created first in `terraform/bootstrap` with local state. Not used: a DynamoDB lock table or a customer-managed KMS key, to keep the project simple.