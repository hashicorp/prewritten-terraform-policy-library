# Copyright IBM Corp. 2026

policytest {
  targets = ["aurora-recovery-point-created.policy.hcl"]
}

inputs {
  aurora-recovery-point-created-recovery_point_age_value = 36
  aurora-recovery-point-created-recovery_point_age_unit  = "hours"
}

# PASS: plan runs every 36 hours, which meets the 36 hour requirement
resource "aws_rds_cluster" "rate_36h_pass" {
  attrs = {
    cluster_identifier      = "aurora-hrs-1"
    engine                  = "aurora-mysql"
    backup_retention_period = 0
    tags                    = {}
    arn                     = "arn:aws:rds:us-east-1:123456789012:cluster:aurora-hrs-1"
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
    iam_role_arn = "arn:aws:iam::123456789012:role/backup-role"
    name         = "selection-rate-36h"
    plan_id      = "plan-rate-36h"
    resources    = ["arn:aws:rds:us-east-1:123456789012:cluster:aurora-hrs-1"]
  }
}

# FAIL: plan runs every 2 days (48 hours), which exceeds 36 hours
resource "aws_rds_cluster" "rate_2d_fail" {
  expect_failure = true
  attrs = {
    cluster_identifier      = "aurora-hrs-2"
    engine                  = "aurora-mysql"
    backup_retention_period = 0
    tags                    = {}
    arn                     = "arn:aws:rds:us-east-1:123456789012:cluster:aurora-hrs-2"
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
    iam_role_arn = "arn:aws:iam::123456789012:role/backup-role"
    name         = "selection-rate-2d"
    plan_id      = "plan-rate-2d"
    resources    = ["arn:aws:rds:us-east-1:123456789012:cluster:aurora-hrs-2"]
  }
}

# FAIL: 1 day of retention (24 hours) does not cover the 36 hour requirement
resource "aws_rds_cluster" "retention_1_day_insufficient_fail" {
  expect_failure = true
  attrs = {
    cluster_identifier      = "aurora-hrs-3"
    engine                  = "aurora-mysql"
    backup_retention_period = 1
    tags                    = {}
    arn                     = "arn:aws:rds:us-east-1:123456789012:cluster:aurora-hrs-3"
  }
}

# PASS: 2 days of retention (48h) covers the 36 hour requirement without a backup plan
resource "aws_rds_cluster" "retention_2_days_pass" {
  attrs = {
    cluster_identifier      = "aurora-hrs-4"
    engine                  = "aurora-mysql"
    backup_retention_period = 2
    tags                    = {}
    arn                     = "arn:aws:rds:us-east-1:123456789012:cluster:aurora-hrs-4"
  }
}
