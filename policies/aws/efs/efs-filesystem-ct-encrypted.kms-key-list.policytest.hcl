# Copyright IBM Corp. 2026

policytest {
  targets = ["efs-filesystem-ct-encrypted.policy.hcl"]
}

inputs {
  efs_kms_key_arns = [
    "arn:aws:kms:us-east-1:123456789012:key/11111111-1111-1111-1111-111111111111",
    "arn:aws:kms:us-east-1:123456789012:key/22222222-2222-2222-2222-222222222222",
  ]
}

# Multi-item list: the key must be one of the listed ARNs
resource "aws_efs_file_system" "pass_key_is_first_allowed" {
  attrs = {
    encrypted = true
    kms_key_id = "arn:aws:kms:us-east-1:123456789012:key/11111111-1111-1111-1111-111111111111"
  }
}

resource "aws_efs_file_system" "pass_key_is_second_allowed" {
  attrs = {
    encrypted = true
    kms_key_id = "arn:aws:kms:us-east-1:123456789012:key/22222222-2222-2222-2222-222222222222"
  }
}

resource "aws_efs_file_system" "fail_key_not_in_list" {
  expect_failure = true
  attrs = {
    encrypted = true
    kms_key_id = "arn:aws:kms:us-east-1:123456789012:key/33333333-3333-3333-3333-333333333333"
  }
}

resource "aws_efs_file_system" "fail_no_key_with_list" {
  expect_failure = true
  attrs = {
    encrypted = true
  }
}
