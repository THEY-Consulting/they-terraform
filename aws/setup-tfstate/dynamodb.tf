resource "aws_dynamodb_table" "tfstate_lock" {
  count = var.create_dynamodb_lock_table ? 1 : 0

  name           = "${var.name}-tfstate-lock"
  read_capacity  = 1
  write_capacity = 1
  hash_key       = "LockID"

  point_in_time_recovery {
    enabled = true
  }

  attribute {
    name = "LockID"
    type = "S"
  }
}

moved {
  from = aws_dynamodb_table.tfstate_lock
  to   = aws_dynamodb_table.tfstate_lock[0]
}
