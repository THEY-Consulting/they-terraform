variable "name" {
  description = "Name of the app"
  type        = string
}

variable "create_dynamodb_lock_table" {
  description = "Create a DynamoDB table for Terraform state locking. Set to false when using S3 native lockfile locking."
  type        = bool
  default     = true
}
