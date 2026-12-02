# Copyright IBM Corp. 2026

policytest {
  targets = ["ebs-backup-recovery-point-created.policy.hcl"]
}

# Explicit 1 day and an explicit empty tag filter behave exactly like the defaults
inputs {
  ebs-backup-recovery-point-created-recovery_point_age_value = 1
  ebs-backup-recovery-point-created-recovery_point_age_unit  = "days"
  ebs-backup-recovery-point-created-resource_tags            = {}
}

# PASS: plan runs every 24 hours, which meets the explicit 1 day requirement
resource "aws_ebs_volume" "rate_24h_pass" {
  attrs = {
    id                = "vol-age-1"
    arn               = "arn:aws:ec2:us-east-1:123456789012:volume/vol-age-1"
    availability_zone = "us-east-1a"
    tags              = { Env = "prod" }
  }
}

resource "aws_backup_plan" "plan_rate_24h" {
  skip = true
  attrs = {
    id   = "plan-rate-24h"
    name = "plan-rate-24h"
    rule = [{
      rule_name         = "rule-rate-24h"
      target_vault_name = "default-vault"
      schedule          = "rate(24 hours)"
    }]
  }
}

resource "aws_backup_selection" "selection_rate_24h" {
  skip = true
  attrs = {
    iam_role_arn = "arn:aws:iam::123456789012:role/backup-role"
    name         = "selection-rate-24h"
    plan_id      = "plan-rate-24h"
    resources    = ["arn:aws:ec2:us-east-1:123456789012:volume/vol-age-1"]
  }
}

# FAIL: plan runs every 25 hours, which exceeds 1 day
resource "aws_ebs_volume" "rate_25h_fail" {
  expect_failure = true
  attrs = {
    id                = "vol-age-2"
    arn               = "arn:aws:ec2:us-east-1:123456789012:volume/vol-age-2"
    availability_zone = "us-east-1a"
    tags              = { Env = "prod" }
  }
}

resource "aws_backup_plan" "plan_rate_25h" {
  skip = true
  attrs = {
    id   = "plan-rate-25h"
    name = "plan-rate-25h"
    rule = [{
      rule_name         = "rule-rate-25h"
      target_vault_name = "default-vault"
      schedule          = "rate(25 hours)"
    }]
  }
}

resource "aws_backup_selection" "selection_rate_25h" {
  skip = true
  attrs = {
    iam_role_arn = "arn:aws:iam::123456789012:role/backup-role"
    name         = "selection-rate-25h"
    plan_id      = "plan-rate-25h"
    resources    = ["arn:aws:ec2:us-east-1:123456789012:volume/vol-age-2"]
  }
}

# FAIL: empty tag filter keeps every volume in scope, tagged volume without backup fails
resource "aws_ebs_volume" "empty_filter_tagged_no_backup_fail" {
  expect_failure = true
  attrs = {
    id                = "vol-age-3"
    arn               = "arn:aws:ec2:us-east-1:123456789012:volume/vol-age-3"
    availability_zone = "us-east-1a"
    tags              = { Team = "data" }
  }
}
