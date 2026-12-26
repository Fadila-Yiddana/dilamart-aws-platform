terraform {
  backend "s3" {
    bucket       = "dilamart-tfstate-fy114915"
    key          = "main/terraform.tfstate"
    region       = "us-east-1"
    encrypt      = true
    use_lockfile = true
  }
}