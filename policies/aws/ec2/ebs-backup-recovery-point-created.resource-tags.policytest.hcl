# Copyright IBM Corp. 2026

policytest {
  targets = ["ebs-backup-recovery-point-created.policy.hcl"]
}

inputs {
  ebs-backup-recovery-point-created-resource_tags = {
    Env  = "prod"
    Team = "data"
  }
}

# FAIL: carries every filter tag with equal values (plus an extra tag), in scope and has no backup plan
resource "aws_ebs_volume" "all_filter_tags_match_fail" {
  expect_failure = true
  attrs = {
    id                = "vol-tag-1"
    arn               = "arn:aws:ec2:us-east-1:123456789012:volume/vol-tag-1"
    availability_zone = "us-east-1a"
    tags = {
      Env   = "prod"
      Team  = "data"
      Owner = "x"
    }
  }
}

# PASS: only one of the two filter tags matches, so the volume is out of scope
resource "aws_ebs_volume" "one_filter_tag_matches_skipped" {
  attrs = {
    id                = "vol-tag-2"
    arn               = "arn:aws:ec2:us-east-1:123456789012:volume/vol-tag-2"
    availability_zone = "us-east-1a"
    tags = {
      Env  = "prod"
      Team = "ops"
    }
  }
}

# PASS: only a subset of the filter tags is present, so the volume is out of scope
resource "aws_ebs_volume" "subset_of_filter_tags_skipped" {
  attrs = {
    id                = "vol-tag-3"
    arn               = "arn:aws:ec2:us-east-1:123456789012:volume/vol-tag-3"
    availability_zone = "us-east-1a"
    tags = {
      Env = "prod"
    }
  }
}

# PASS: no tags at all, so the volume is out of scope
resource "aws_ebs_volume" "no_tags_skipped" {
  attrs = {
    id                = "vol-tag-4"
    arn               = "arn:aws:ec2:us-east-1:123456789012:volume/vol-tag-4"
    availability_zone = "us-east-1a"
  }
}
