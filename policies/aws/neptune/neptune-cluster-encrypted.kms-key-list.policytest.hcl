# Copyright IBM Corp. 2026

policytest {
  targets = ["neptune-cluster-encrypted.policy.hcl"]
}

inputs {
  neptune-cluster-encrypted-kms-key-arns = [
    "arn:aws:kms:us-east-1:123456789012:key/11111111-1111-1111-1111-111111111111",
    "arn:aws:kms:us-east-1:123456789012:key/22222222-2222-2222-2222-222222222222",
  ]
}

# Multi-item list: the key must be one of the listed ARNs
resource "aws_neptune_cluster" "pass_key_is_first_allowed" {
  attrs = {
    storage_encrypted = true
    cluster_identifier = "neptune-kms-list"
    engine = "neptune"
    kms_key_arn = "arn:aws:kms:us-east-1:123456789012:key/11111111-1111-1111-1111-111111111111"
  }
}

resource "aws_neptune_cluster" "pass_key_is_second_allowed" {
  attrs = {
    storage_encrypted = true
    cluster_identifier = "neptune-kms-list"
    engine = "neptune"
    kms_key_arn = "arn:aws:kms:us-east-1:123456789012:key/22222222-2222-2222-2222-222222222222"
  }
}

resource "aws_neptune_cluster" "fail_key_not_in_list" {
  expect_failure = true
  attrs = {
    storage_encrypted = true
    cluster_identifier = "neptune-kms-list"
    engine = "neptune"
    kms_key_arn = "arn:aws:kms:us-east-1:123456789012:key/33333333-3333-3333-3333-333333333333"
  }
}
