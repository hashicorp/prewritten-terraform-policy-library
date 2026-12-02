# Copyright IBM Corp. 2026

policytest {
  targets = ["ec2-backup-recovery-point-time-period.policy.hcl"]
}

inputs {
  ec2-backup-recovery-point-time-period-recovery_point_age_value = 36
  ec2-backup-recovery-point-time-period-recovery_point_age_unit  = "hours"
}

# PASS: plan runs every 36 hours, which meets the 36 hour requirement
resource "aws_instance" "rate_36h_pass" {
  attrs = {
    ami = "ami-12345678"
    id  = "i-hrs-1"
    arn = "arn:aws:ec2:us-east-1:123456789012:instance/i-hrs-1"
  }
}

resource "aws_backup_plan" "plan_rate_36h" {
  skip = true
  attrs = {
    id   = "plan-rate-36h"
    arn  = "arn:aws:backup:us-east-1:123456789012:backup-plan:plan-rate-36h"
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
    id           = "selection-rate-36h"
    name         = "selection-rate-36h"
    iam_role_arn = "arn:aws:iam::123456789012:role/backup-role"
    plan_id      = "plan-rate-36h"
    resources    = ["arn:aws:ec2:us-east-1:123456789012:instance/i-hrs-1"]
  }
}

# FAIL: plan runs every 2 days (48 hours), which exceeds 36 hours
resource "aws_instance" "rate_2d_fail" {
  expect_failure = true
  attrs = {
    ami = "ami-12345678"
    id  = "i-hrs-2"
    arn = "arn:aws:ec2:us-east-1:123456789012:instance/i-hrs-2"
  }
}

resource "aws_backup_plan" "plan_rate_2d" {
  skip = true
  attrs = {
    id   = "plan-rate-2d"
    arn  = "arn:aws:backup:us-east-1:123456789012:backup-plan:plan-rate-2d"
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
    id           = "selection-rate-2d"
    name         = "selection-rate-2d"
    iam_role_arn = "arn:aws:iam::123456789012:role/backup-role"
    plan_id      = "plan-rate-2d"
    resources    = ["arn:aws:ec2:us-east-1:123456789012:instance/i-hrs-2"]
  }
}
