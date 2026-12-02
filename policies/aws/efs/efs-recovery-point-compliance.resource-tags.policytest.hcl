# Copyright IBM Corp. 2026

policytest {
  targets = ["efs-recovery-point-compliance.policy.hcl"]
}

inputs {
  efs-recovery-point-compliance-resource_tags = {
    Env  = "prod"
    Team = "data"
  }
}

# FAIL: carries every filter tag with equal values (plus an extra tag), in scope and has no backup plan
resource "aws_efs_file_system" "all_filter_tags_match_fail" {
  expect_failure = true
  attrs = {
    id             = "fs-tag-0001"
    arn            = "arn:aws:elasticfilesystem:us-east-1:123456789012:file-system/fs-tag-0001"
    creation_token = "efs-tag-all-match"
    encrypted      = true
    tags = {
      Env   = "prod"
      Team  = "data"
      Owner = "x"
    }
  }
}

# PASS: only one of the two filter tags matches, so the file system is out of scope
resource "aws_efs_file_system" "one_filter_tag_matches_skipped" {
  attrs = {
    id             = "fs-tag-0002"
    arn            = "arn:aws:elasticfilesystem:us-east-1:123456789012:file-system/fs-tag-0002"
    creation_token = "efs-tag-one-match"
    encrypted      = true
    tags = {
      Env  = "prod"
      Team = "ops"
    }
  }
}

# PASS: only a subset of the filter tags is present, so the file system is out of scope
resource "aws_efs_file_system" "subset_of_filter_tags_skipped" {
  attrs = {
    id             = "fs-tag-0003"
    arn            = "arn:aws:elasticfilesystem:us-east-1:123456789012:file-system/fs-tag-0003"
    creation_token = "efs-tag-subset"
    encrypted      = true
    tags = {
      Env = "prod"
    }
  }
}

# PASS: no tags at all, so the file system is out of scope
resource "aws_efs_file_system" "no_tags_skipped" {
  attrs = {
    id             = "fs-tag-0004"
    arn            = "arn:aws:elasticfilesystem:us-east-1:123456789012:file-system/fs-tag-0004"
    creation_token = "efs-tag-none"
    encrypted      = true
    tags           = {}
  }
}
