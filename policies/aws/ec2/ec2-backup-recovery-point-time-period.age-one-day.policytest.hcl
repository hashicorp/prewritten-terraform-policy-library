# Copyright IBM Corp. 2026

policytest {
  targets = ["ec2-backup-recovery-point-time-period.policy.hcl"]
}

# Explicit 1 day and an explicit empty tag filter behave exactly like the defaults
inputs {
  ec2-backup-recovery-point-time-period-recovery_point_age_value = 1
  ec2-backup-recovery-point-time-period-recovery_point_age_unit  = "days"
  ec2-backup-recovery-point-time-period-resource_tags            = {}
}

# PASS: plan runs every 24 hours, which meets the explicit 1 day requirement
resource "aws_instance" "rate_24h_pass" {
  attrs = {
    ami  = "ami-12345678"
    id   = "i-age-1"
    arn  = "arn:aws:ec2:us-east-1:123456789012:instance/i-age-1"
    tags = { Env = "prod" }
  }
}

resource "aws_backup_plan" "plan_rate_24h" {
  skip = true
  attrs = {
    id   = "plan-rate-24h"
    arn  = "arn:aws:backup:us-east-1:123456789012:backup-plan:plan-rate-24h"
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
    id           = "selection-rate-24h"
    name         = "selection-rate-24h"
    iam_role_arn = "arn:aws:iam::123456789012:role/backup-role"
    plan_id      = "plan-rate-24h"
    resources    = ["arn:aws:ec2:us-east-1:123456789012:instance/i-age-1"]
  }
}

# FAIL: plan runs every 25 hours, which exceeds 1 day
resource "aws_instance" "rate_25h_fail" {
  expect_failure = true
  attrs = {
    ami  = "ami-12345678"
    id   = "i-age-2"
    arn  = "arn:aws:ec2:us-east-1:123456789012:instance/i-age-2"
    tags = { Env = "prod" }
  }
}

resource "aws_backup_plan" "plan_rate_25h" {
  skip = true
  attrs = {
    id   = "plan-rate-25h"
    arn  = "arn:aws:backup:us-east-1:123456789012:backup-plan:plan-rate-25h"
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
    id           = "selection-rate-25h"
    name         = "selection-rate-25h"
    iam_role_arn = "arn:aws:iam::123456789012:role/backup-role"
    plan_id      = "plan-rate-25h"
    resources    = ["arn:aws:ec2:us-east-1:123456789012:instance/i-age-2"]
  }
}

# FAIL: empty tag filter keeps every instance in scope, tagged instance without backup fails
resource "aws_instance" "empty_filter_tagged_no_backup_fail" {
  expect_failure = true
  attrs = {
    ami  = "ami-12345678"
    id   = "i-age-3"
    arn  = "arn:aws:ec2:us-east-1:123456789012:instance/i-age-3"
    tags = { Team = "data" }
  }
}
