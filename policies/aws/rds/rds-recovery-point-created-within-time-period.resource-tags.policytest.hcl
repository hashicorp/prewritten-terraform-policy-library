# Copyright IBM Corp. 2026

policytest {
  targets = ["rds-recovery-point-created-within-time-period.policy.hcl"]
}

inputs {
  rds-recovery-point-created-within-time-period-resource_tags = {
    Env  = "prod"
    Team = "data"
  }
}

# FAIL: carries every filter tag with equal values (plus an extra tag), in scope and not in any backup selection
resource "aws_db_instance" "all_filter_tags_match_fail" {
  expect_failure = true
  attrs = {
    identifier              = "tag-all-match-db"
    arn                     = "arn:aws:rds:us-east-1:123456789012:db:tag-all-match-db"
    backup_retention_period = 7
    tags = {
      Env   = "prod"
      Team  = "data"
      Owner = "x"
    }
  }
}

# PASS: only one of the two filter tags matches, so the instance is out of scope
resource "aws_db_instance" "one_filter_tag_matches_skipped" {
  attrs = {
    identifier              = "tag-one-match-db"
    arn                     = "arn:aws:rds:us-east-1:123456789012:db:tag-one-match-db"
    backup_retention_period = 7
    tags = {
      Env  = "prod"
      Team = "ops"
    }
  }
}

# PASS: only a subset of the filter tags is present, so the instance is out of scope
resource "aws_db_instance" "subset_of_filter_tags_skipped" {
  attrs = {
    identifier              = "tag-subset-db"
    arn                     = "arn:aws:rds:us-east-1:123456789012:db:tag-subset-db"
    backup_retention_period = 7
    tags = {
      Env = "prod"
    }
  }
}

# FAIL: same rules for clusters, all filter tags match
resource "aws_rds_cluster" "all_filter_tags_match_cluster_fail" {
  expect_failure = true
  attrs = {
    cluster_identifier      = "tag-all-match-cluster"
    arn                     = "arn:aws:rds:us-east-1:123456789012:cluster:tag-all-match-cluster"
    backup_retention_period = 7
    tags = {
      Env  = "prod"
      Team = "data"
    }
  }
}

# PASS: only one of the two filter tags matches, so the cluster is out of scope
resource "aws_rds_cluster" "one_filter_tag_matches_cluster_skipped" {
  attrs = {
    cluster_identifier      = "tag-one-match-cluster"
    arn                     = "arn:aws:rds:us-east-1:123456789012:cluster:tag-one-match-cluster"
    backup_retention_period = 7
    tags = {
      Env  = "dev"
      Team = "data"
    }
  }
}
