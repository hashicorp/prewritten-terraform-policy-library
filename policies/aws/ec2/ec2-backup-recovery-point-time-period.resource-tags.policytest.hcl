# Copyright IBM Corp. 2026

policytest {
  targets = ["ec2-backup-recovery-point-time-period.policy.hcl"]
}

inputs {
  ec2-backup-recovery-point-time-period-resource_tags = {
    Env  = "prod"
    Team = "data"
  }
}

# FAIL: carries every filter tag with equal values (plus an extra tag), in scope and has no backup plan
resource "aws_instance" "all_filter_tags_match_fail" {
  expect_failure = true
  attrs = {
    ami = "ami-12345678"
    id  = "i-tag-1"
    arn = "arn:aws:ec2:us-east-1:123456789012:instance/i-tag-1"
    tags = {
      Env   = "prod"
      Team  = "data"
      Owner = "x"
    }
  }
}

# PASS: only one of the two filter tags matches, so the instance is out of scope
resource "aws_instance" "one_filter_tag_matches_skipped" {
  attrs = {
    ami = "ami-12345678"
    id  = "i-tag-2"
    arn = "arn:aws:ec2:us-east-1:123456789012:instance/i-tag-2"
    tags = {
      Env  = "prod"
      Team = "ops"
    }
  }
}

# PASS: only a subset of the filter tags is present, so the instance is out of scope
resource "aws_instance" "subset_of_filter_tags_skipped" {
  attrs = {
    ami = "ami-12345678"
    id  = "i-tag-3"
    arn = "arn:aws:ec2:us-east-1:123456789012:instance/i-tag-3"
    tags = {
      Env = "prod"
    }
  }
}

# PASS: no tags at all, so the instance is out of scope
resource "aws_instance" "no_tags_skipped" {
  attrs = {
    ami  = "ami-12345678"
    id   = "i-tag-4"
    arn  = "arn:aws:ec2:us-east-1:123456789012:instance/i-tag-4"
    tags = null
  }
}
