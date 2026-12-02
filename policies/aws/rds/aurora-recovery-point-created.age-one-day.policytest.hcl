# Copyright IBM Corp. 2026

policytest {
  targets = ["aurora-recovery-point-created.policy.hcl"]
}

# Explicit 1 day and an explicit empty tag filter behave exactly like the defaults
inputs {
  aurora-recovery-point-created-recovery_point_age_value = 1
  aurora-recovery-point-created-recovery_point_age_unit  = "days"
  aurora-recovery-point-created-resource_tags            = {}
}

# PASS: plan runs every 24 hours, which meets the explicit 1 day requirement
resource "aws_rds_cluster" "rate_24h_pass" {
  attrs = {
    cluster_identifier      = "aurora-age-1"
    engine                  = "aurora-mysql"
    backup_retention_period = 0
    tags                    = { Env = "prod" }
    arn                     = "arn:aws:rds:us-east-1:123456789012:cluster:aurora-age-1"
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
    iam_role_arn = "arn:aws:iam::123456789012:role/backup-role"
    name         = "selection-rate-24h"
    plan_id      = "plan-rate-24h"
    resources    = ["arn:aws:rds:us-east-1:123456789012:cluster:aurora-age-1"]
  }
}

# FAIL: plan runs every 25 hours and retention is 0, so 1 day is not met
resource "aws_rds_cluster" "rate_25h_fail" {
  expect_failure = true
  attrs = {
    cluster_identifier      = "aurora-age-2"
    engine                  = "aurora-mysql"
    backup_retention_period = 0
    tags                    = { Env = "prod" }
    arn                     = "arn:aws:rds:us-east-1:123456789012:cluster:aurora-age-2"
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
    iam_role_arn = "arn:aws:iam::123456789012:role/backup-role"
    name         = "selection-rate-25h"
    plan_id      = "plan-rate-25h"
    resources    = ["arn:aws:rds:us-east-1:123456789012:cluster:aurora-age-2"]
  }
}

# PASS: 1 day of retention covers the explicit 1 day requirement without a backup plan
resource "aws_rds_cluster" "retention_1_day_pass" {
  attrs = {
    cluster_identifier      = "aurora-age-3"
    engine                  = "aurora-mysql"
    backup_retention_period = 1
    tags                    = { Team = "data" }
    arn                     = "arn:aws:rds:us-east-1:123456789012:cluster:aurora-age-3"
  }
}

# FAIL: empty tag filter keeps every cluster in scope, tagged cluster without backup fails
resource "aws_rds_cluster" "empty_filter_tagged_no_backup_fail" {
  expect_failure = true
  attrs = {
    cluster_identifier      = "aurora-age-4"
    engine                  = "aurora-mysql"
    backup_retention_period = 0
    tags                    = { Team = "data" }
    arn                     = "arn:aws:rds:us-east-1:123456789012:cluster:aurora-age-4"
  }
}
