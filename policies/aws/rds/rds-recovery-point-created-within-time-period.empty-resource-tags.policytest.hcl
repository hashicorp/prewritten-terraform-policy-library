# Copyright IBM Corp. 2026

policytest {
  targets = ["rds-recovery-point-created-within-time-period.policy.hcl"]
}

# An explicit empty map means no tag filter: every instance is in scope
inputs {
  rds-recovery-point-created-within-time-period-resource_tags = {}
}

# FAIL: tagged instance not in any backup selection is in scope
resource "aws_db_instance" "empty_filter_tagged_fail" {
  expect_failure = true
  attrs = {
    identifier              = "empty-filter-db"
    arn                     = "arn:aws:rds:us-east-1:123456789012:db:empty-filter-db"
    backup_retention_period = 7
    tags                    = { Team = "data" }
  }
}

# FAIL: untagged cluster not in any backup selection is in scope
resource "aws_rds_cluster" "empty_filter_untagged_cluster_fail" {
  expect_failure = true
  attrs = {
    cluster_identifier      = "empty-filter-cluster"
    arn                     = "arn:aws:rds:us-east-1:123456789012:cluster:empty-filter-cluster"
    backup_retention_period = 7
    tags                    = {}
  }
}
