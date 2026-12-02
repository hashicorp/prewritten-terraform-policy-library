# Copyright IBM Corp. 2026

policytest {
  targets = ["ebs-backup-recovery-point-created.policy.hcl"]
}

inputs {
  ebs-backup-recovery-point-created-recovery_point_age_value = 36
  ebs-backup-recovery-point-created-recovery_point_age_unit  = "hours"
}

# PASS: plan runs every 36 hours, which meets the 36 hour requirement
resource "aws_ebs_volume" "rate_36h_pass" {
  attrs = {
    id                = "vol-hrs-1"
    arn               = "arn:aws:ec2:us-east-1:123456789012:volume/vol-hrs-1"
    availability_zone = "us-east-1a"
  }
}

resource "aws_backup_plan" "plan_rate_36h" {
  skip = true
  attrs = {
    id   = "plan-rate-36h"
    name = "plan-rate-36h"
    rule = [{
      rule_name         = "rule-rate-36h"
      target_vault_name = "default-vault"
      schedule          = "rate(36 hours)"
    }]
  }
}

resource "aws_backup_selection" "selection_rate_36h" {
  skip = true
  attrs = {
    iam_role_arn = "arn:aws:iam::123456789012:role/backup-role"
    name         = "selection-rate-36h"
    plan_id      = "plan-rate-36h"
    resources    = ["arn:aws:ec2:us-east-1:123456789012:volume/vol-hrs-1"]
  }
}

# FAIL: plan runs every 2 days (48 hours), which exceeds 36 hours
resource "aws_ebs_volume" "rate_2d_fail" {
  expect_failure = true
  attrs = {
    id                = "vol-hrs-2"
    arn               = "arn:aws:ec2:us-east-1:123456789012:volume/vol-hrs-2"
    availability_zone = "us-east-1a"
  }
}

resource "aws_backup_plan" "plan_rate_2d" {
  skip = true
  attrs = {
    id   = "plan-rate-2d"
    name = "plan-rate-2d"
    rule = [{
      rule_name         = "rule-rate-2d"
      target_vault_name = "default-vault"
      schedule          = "rate(2 days)"
    }]
  }
}

resource "aws_backup_selection" "selection_rate_2d" {
  skip = true
  attrs = {
    iam_role_arn = "arn:aws:iam::123456789012:role/backup-role"
    name         = "selection-rate-2d"
    plan_id      = "plan-rate-2d"
    resources    = ["arn:aws:ec2:us-east-1:123456789012:volume/vol-hrs-2"]
  }
}
