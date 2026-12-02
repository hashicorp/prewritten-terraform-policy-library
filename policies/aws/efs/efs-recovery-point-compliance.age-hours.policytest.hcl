# Copyright IBM Corp. 2026

policytest {
  targets = ["efs-recovery-point-compliance.policy.hcl"]
}

inputs {
  efs-recovery-point-compliance-recovery_point_age_value = 36
  efs-recovery-point-compliance-recovery_point_age_unit  = "hours"
}

# PASS: plan runs every 36 hours, which meets the 36 hour requirement
resource "aws_efs_file_system" "rate_36h_pass" {
  attrs = {
    id             = "fs-hrs-0001"
    arn            = "arn:aws:elasticfilesystem:us-east-1:123456789012:file-system/fs-hrs-0001"
    creation_token = "efs-hrs-36h"
    encrypted      = true
    tags           = {}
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
    id           = "selection-rate-36h"
    name         = "selection-rate-36h"
    plan_id      = "plan-rate-36h"
    iam_role_arn = "arn:aws:iam::123456789012:role/backup-role"
    resources    = ["arn:aws:elasticfilesystem:us-east-1:123456789012:file-system/fs-hrs-0001"]
  }
}

# FAIL: plan runs every 2 days (48 hours), which exceeds 36 hours
resource "aws_efs_file_system" "rate_2d_fail" {
  expect_failure = true
  attrs = {
    id             = "fs-hrs-0002"
    arn            = "arn:aws:elasticfilesystem:us-east-1:123456789012:file-system/fs-hrs-0002"
    creation_token = "efs-hrs-2d"
    encrypted      = true
    tags           = {}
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
    id           = "selection-rate-2d"
    name         = "selection-rate-2d"
    plan_id      = "plan-rate-2d"
    iam_role_arn = "arn:aws:iam::123456789012:role/backup-role"
    resources    = ["arn:aws:elasticfilesystem:us-east-1:123456789012:file-system/fs-hrs-0002"]
  }
}
