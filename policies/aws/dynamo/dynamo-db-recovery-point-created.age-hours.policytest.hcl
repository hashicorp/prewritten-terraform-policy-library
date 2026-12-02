# Copyright IBM Corp. 2026

policytest {
  targets = ["dynamo-db-recovery-point-created.policy.hcl"]
}

inputs {
  dynamo-db-recovery-point-created-recovery_point_age_value = 36
  dynamo-db-recovery-point-created-recovery_point_age_unit  = "hours"
}

# PASS: plan runs every 36 hours, which meets the 36 hour requirement
resource "aws_dynamodb_table" "rate_36h_pass" {
  attrs = {
    name                   = "hrs-36h-table"
    hash_key               = "id"
    attribute              = [{ name = "id", type = "S" }]
    billing_mode           = "PAY_PER_REQUEST"
    point_in_time_recovery = [{ enabled = false }]
    tags                   = {}
    arn                    = "arn:aws:dynamodb:us-east-1:111111111111:table/hrs-36h-table"
  }
}

resource "aws_backup_plan" "plan_rate_36h" {
  skip = true
  attrs = {
    id   = "plan-rate-36h"
    arn  = "arn:aws:backup:us-east-1:111111111111:backup-plan:plan-rate-36h"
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
    iam_role_arn  = "arn:aws:iam::111111111111:role/backup-role"
    name          = "selection-rate-36h"
    plan_id       = "plan-rate-36h"
    resources     = ["arn:aws:dynamodb:us-east-1:111111111111:table/hrs-36h-table"]
    selection_tag = []
  }
}

# FAIL: plan runs every 2 days (48 hours), which exceeds 36 hours
resource "aws_dynamodb_table" "rate_2d_fail" {
  expect_failure = true
  attrs = {
    name                   = "hrs-2d-table"
    hash_key               = "id"
    attribute              = [{ name = "id", type = "S" }]
    billing_mode           = "PAY_PER_REQUEST"
    point_in_time_recovery = [{ enabled = false }]
    tags                   = {}
    arn                    = "arn:aws:dynamodb:us-east-1:111111111111:table/hrs-2d-table"
  }
}

resource "aws_backup_plan" "plan_rate_2d" {
  skip = true
  attrs = {
    id   = "plan-rate-2d"
    arn  = "arn:aws:backup:us-east-1:111111111111:backup-plan:plan-rate-2d"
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
    iam_role_arn  = "arn:aws:iam::111111111111:role/backup-role"
    name          = "selection-rate-2d"
    plan_id       = "plan-rate-2d"
    resources     = ["arn:aws:dynamodb:us-east-1:111111111111:table/hrs-2d-table"]
    selection_tag = []
  }
}
