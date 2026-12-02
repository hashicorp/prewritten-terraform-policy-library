# Copyright IBM Corp. 2026

policytest {
  targets = ["dynamo-db-recovery-point-created.policy.hcl"]
}

# Explicit 1 day and an explicit empty tag filter behave exactly like the defaults
inputs {
  dynamo-db-recovery-point-created-recovery_point_age_value = 1
  dynamo-db-recovery-point-created-recovery_point_age_unit  = "days"
  dynamo-db-recovery-point-created-resource_tags            = {}
}

# PASS: plan runs every 24 hours, which meets the explicit 1 day requirement
resource "aws_dynamodb_table" "rate_24h_pass" {
  attrs = {
    name                   = "age-24h-table"
    hash_key               = "id"
    attribute              = [{ name = "id", type = "S" }]
    billing_mode           = "PAY_PER_REQUEST"
    point_in_time_recovery = [{ enabled = false }]
    tags                   = { Env = "prod" }
    arn                    = "arn:aws:dynamodb:us-east-1:111111111111:table/age-24h-table"
  }
}

resource "aws_backup_plan" "plan_rate_24h" {
  skip = true
  attrs = {
    id   = "plan-rate-24h"
    arn  = "arn:aws:backup:us-east-1:111111111111:backup-plan:plan-rate-24h"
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
    iam_role_arn  = "arn:aws:iam::111111111111:role/backup-role"
    name          = "selection-rate-24h"
    plan_id       = "plan-rate-24h"
    resources     = ["arn:aws:dynamodb:us-east-1:111111111111:table/age-24h-table"]
    selection_tag = []
  }
}

# FAIL: plan runs every 25 hours, which exceeds 1 day
resource "aws_dynamodb_table" "rate_25h_fail" {
  expect_failure = true
  attrs = {
    name                   = "age-25h-table"
    hash_key               = "id"
    attribute              = [{ name = "id", type = "S" }]
    billing_mode           = "PAY_PER_REQUEST"
    point_in_time_recovery = [{ enabled = false }]
    tags                   = { Env = "prod" }
    arn                    = "arn:aws:dynamodb:us-east-1:111111111111:table/age-25h-table"
  }
}

resource "aws_backup_plan" "plan_rate_25h" {
  skip = true
  attrs = {
    id   = "plan-rate-25h"
    arn  = "arn:aws:backup:us-east-1:111111111111:backup-plan:plan-rate-25h"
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
    iam_role_arn  = "arn:aws:iam::111111111111:role/backup-role"
    name          = "selection-rate-25h"
    plan_id       = "plan-rate-25h"
    resources     = ["arn:aws:dynamodb:us-east-1:111111111111:table/age-25h-table"]
    selection_tag = []
  }
}

# FAIL: empty tag filter keeps every table in scope, tagged table without backup fails
resource "aws_dynamodb_table" "empty_filter_tagged_no_backup_fail" {
  expect_failure = true
  attrs = {
    name                   = "age-none-table"
    hash_key               = "id"
    attribute              = [{ name = "id", type = "S" }]
    billing_mode           = "PAY_PER_REQUEST"
    point_in_time_recovery = [{ enabled = false }]
    tags                   = { Team = "data" }
    arn                    = "arn:aws:dynamodb:us-east-1:111111111111:table/age-none-table"
  }
}
