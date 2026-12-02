# Copyright IBM Corp. 2026

policytest {
  targets = ["redshift-cluster-kms-enabled.policy.hcl"]
}

inputs {
  redshift-cluster-kms-enabled-kms-key-arns = [
    "arn:aws:kms:us-east-1:123456789012:key/11111111-1111-1111-1111-111111111111",
    "arn:aws:kms:us-east-1:123456789012:key/22222222-2222-2222-2222-222222222222",
  ]
}

# Multi-item list: the key must be one of the listed ARNs
resource "aws_redshift_cluster" "pass_key_is_first_allowed" {
  attrs = {
    encrypted = "true"
    cluster_identifier = "redshift-kms-list"
    node_type = "dc2.large"
    kms_key_id = "arn:aws:kms:us-east-1:123456789012:key/11111111-1111-1111-1111-111111111111"
  }
}

resource "aws_redshift_cluster" "pass_key_is_second_allowed" {
  attrs = {
    encrypted = "true"
    cluster_identifier = "redshift-kms-list"
    node_type = "dc2.large"
    kms_key_id = "arn:aws:kms:us-east-1:123456789012:key/22222222-2222-2222-2222-222222222222"
  }
}

resource "aws_redshift_cluster" "fail_key_not_in_list" {
  expect_failure = true
  attrs = {
    encrypted = "true"
    cluster_identifier = "redshift-kms-list"
    node_type = "dc2.large"
    kms_key_id = "arn:aws:kms:us-east-1:123456789012:key/33333333-3333-3333-3333-333333333333"
  }
}
