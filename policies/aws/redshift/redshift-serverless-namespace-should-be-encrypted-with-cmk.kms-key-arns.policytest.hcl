# Copyright IBM Corp. 2026

policytest {
  targets = ["redshift-serverless-namespace-should-be-encrypted-with-cmk.policy.hcl"]
}

inputs {
  redshift-serverless-kmsKeyArns = [
    "arn:aws:kms:us-east-1:123456789012:key/11111111-1111-1111-1111-111111111111",
    "arn:aws:kms:us-east-1:123456789012:key/22222222-2222-2222-2222-222222222222",
  ]
}

# PASS: key is the first listed ARN
resource "aws_redshiftserverless_namespace" "pass_first_listed_key" {
  attrs = {
    namespace_name = "ns-first"
    kms_key_id     = "arn:aws:kms:us-east-1:123456789012:key/11111111-1111-1111-1111-111111111111"
  }
}

# PASS: key is the second listed ARN
resource "aws_redshiftserverless_namespace" "pass_second_listed_key" {
  attrs = {
    namespace_name = "ns-second"
    kms_key_id     = "arn:aws:kms:us-east-1:123456789012:key/22222222-2222-2222-2222-222222222222"
  }
}

# FAIL: key is not in the list
resource "aws_redshiftserverless_namespace" "fail_unlisted_key" {
  expect_failure = true
  attrs = {
    namespace_name = "ns-unlisted"
    kms_key_id     = "arn:aws:kms:us-east-1:123456789012:key/33333333-3333-3333-3333-333333333333"
  }
}
