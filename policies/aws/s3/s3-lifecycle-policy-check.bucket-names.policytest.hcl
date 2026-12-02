# Copyright IBM Corp. 2026

policytest {
  targets = ["s3-lifecycle-policy-check.policy.hcl"]
}

inputs {
  bucketNames = ["scoped-bucket-a", "scoped-bucket-b"]
}

# PASS: bucket is not in the list, so it is out of scope
resource "aws_s3_bucket" "pass_out_of_scope_bucket" {
  attrs = { bucket = "unscoped-bucket" }
}

# FAIL: first listed bucket has no lifecycle configuration
resource "aws_s3_bucket" "fail_first_listed_bucket" {
  expect_failure = true
  attrs = { bucket = "scoped-bucket-a" }
}

# FAIL: second listed bucket has no lifecycle configuration
resource "aws_s3_bucket" "fail_second_listed_bucket" {
  expect_failure = true
  attrs = { bucket = "scoped-bucket-b" }
}
