# Copyright IBM Corp. 2026

policytest {
  targets = ["aurora-recovery-point-created.policy.hcl"]
}

inputs {
  aurora-recovery-point-created-resource_tags = {
    Env  = "prod"
    Team = "data"
  }
}

# FAIL: carries every filter tag with equal values (plus an extra tag), in scope and has no backup
resource "aws_rds_cluster" "all_filter_tags_match_fail" {
  expect_failure = true
  attrs = {
    cluster_identifier      = "aurora-tag-1"
    engine                  = "aurora-mysql"
    backup_retention_period = 0
    arn                     = "arn:aws:rds:us-east-1:123456789012:cluster:aurora-tag-1"
    tags = {
      Env   = "prod"
      Team  = "data"
      Owner = "x"
    }
  }
}

# PASS: only one of the two filter tags matches, so the cluster is out of scope
resource "aws_rds_cluster" "one_filter_tag_matches_skipped" {
  attrs = {
    cluster_identifier      = "aurora-tag-2"
    engine                  = "aurora-mysql"
    backup_retention_period = 0
    arn                     = "arn:aws:rds:us-east-1:123456789012:cluster:aurora-tag-2"
    tags = {
      Env  = "prod"
      Team = "ops"
    }
  }
}

# PASS: only a subset of the filter tags is present, so the cluster is out of scope
resource "aws_rds_cluster" "subset_of_filter_tags_skipped" {
  attrs = {
    cluster_identifier      = "aurora-tag-3"
    engine                  = "aurora-postgresql"
    backup_retention_period = 0
    arn                     = "arn:aws:rds:us-east-1:123456789012:cluster:aurora-tag-3"
    tags = {
      Env = "prod"
    }
  }
}

# PASS: no tags at all, so the cluster is out of scope
resource "aws_rds_cluster" "no_tags_skipped" {
  attrs = {
    cluster_identifier      = "aurora-tag-4"
    engine                  = "aurora-mysql"
    backup_retention_period = 0
    arn                     = "arn:aws:rds:us-east-1:123456789012:cluster:aurora-tag-4"
    tags                    = null
  }
}
