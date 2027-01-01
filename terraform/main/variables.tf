variable "nat_gateway_count" {
  type        = number
  default     = 0
  description = "NAT gateways: 0 (off), 1 (cost mode) or 2 (one per zone)"

  validation {
    condition     = contains([0, 1, 2], var.nat_gateway_count)
    error_message = "nat_gateway_count must be 0, 1 or 2."
  }
}

variable "enable_database" {
  type        = bool
  default     = false
  description = "Create the database. Turn on only while working on it."
}
