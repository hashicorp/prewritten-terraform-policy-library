# Copyright IBM Corp. 2026

policytest {
  targets = ["elasticache-repl-grp-encrypted-at-rest.policy.hcl"]
}

inputs {
  approved_kms_keys = [
    "arn:aws:kms:us-east-1:123456789012:key/11111111-1111-1111-1111-111111111111",
    "arn:aws:kms:us-east-1:123456789012:key/22222222-2222-2222-2222-222222222222",
  ]
}

# PASS: key is the first approved key
resource "aws_elasticache_replication_group" "pass_first_approved_key" {
  attrs = {
    replication_group_id       = "rg-first-key"
    engine                     = "redis"
    at_rest_encryption_enabled = "true"
    kms_key_id                 = "arn:aws:kms:us-east-1:123456789012:key/11111111-1111-1111-1111-111111111111"
  }
}

# PASS: key is the second approved key
resource "aws_elasticache_replication_group" "pass_second_approved_key" {
  attrs = {
    replication_group_id       = "rg-second-key"
    engine                     = "redis"
    at_rest_encryption_enabled = "true"
    kms_key_id                 = "arn:aws:kms:us-east-1:123456789012:key/22222222-2222-2222-2222-222222222222"
  }
}

# FAIL: key is not in the approved list
resource "aws_elasticache_replication_group" "fail_unapproved_key" {
  expect_failure = true
  attrs = {
    replication_group_id       = "rg-unapproved-key"
    engine                     = "redis"
    at_rest_encryption_enabled = "true"
    kms_key_id                 = "arn:aws:kms:us-east-1:123456789012:key/33333333-3333-3333-3333-333333333333"
  }
}
