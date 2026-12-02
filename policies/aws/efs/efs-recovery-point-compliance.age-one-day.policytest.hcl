# Copyright IBM Corp. 2026

policytest {
  targets = ["efs-recovery-point-compliance.policy.hcl"]
}

# Explicit 1 day and an explicit empty tag filter behave exactly like the defaults
inputs {
  efs-recovery-point-compliance-recovery_point_age_value = 1
  efs-recovery-point-compliance-recovery_point_age_unit  = "days"
  efs-recovery-point-compliance-resource_tags            = {}
}

# PASS: plan runs every 24 hours, which meets the explicit 1 day requirement
resource "aws_efs_file_system" "rate_24h_pass" {
  attrs = {
    id             = "fs-age-0001"
    arn            = "arn:aws:elasticfilesystem:us-east-1:123456789012:file-system/fs-age-0001"
    creation_token = "efs-age-24h"
    encrypted      = true
    tags           = { Env = "prod" }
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
    id           = "selection-rate-24h"
    name         = "selection-rate-24h"
    plan_id      = "plan-rate-24h"
    iam_role_arn = "arn:aws:iam::123456789012:role/backup-role"
    resources    = ["arn:aws:elasticfilesystem:us-east-1:123456789012:file-system/fs-age-0001"]
  }
}

# FAIL: plan runs every 25 hours, which exceeds 1 day
resource "aws_efs_file_system" "rate_25h_fail" {
  expect_failure = true
  attrs = {
    id             = "fs-age-0002"
    arn            = "arn:aws:elasticfilesystem:us-east-1:123456789012:file-system/fs-age-0002"
    creation_token = "efs-age-25h"
    encrypted      = true
    tags           = { Env = "prod" }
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
    id           = "selection-rate-25h"
    name         = "selection-rate-25h"
    plan_id      = "plan-rate-25h"
    iam_role_arn = "arn:aws:iam::123456789012:role/backup-role"
    resources    = ["arn:aws:elasticfilesystem:us-east-1:123456789012:file-system/fs-age-0002"]
  }
}

# FAIL: empty tag filter keeps every file system in scope, tagged file system without backup fails
resource "aws_efs_file_system" "empty_filter_tagged_no_backup_fail" {
  expect_failure = true
  attrs = {
    id             = "fs-age-0003"
    arn            = "arn:aws:elasticfilesystem:us-east-1:123456789012:file-system/fs-age-0003"
    creation_token = "efs-age-none"
    encrypted      = true
    tags           = { Team = "data" }
  }
}
