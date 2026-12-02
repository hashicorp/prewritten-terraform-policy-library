# Copyright IBM Corp. 2026

policytest {
  targets = ["dynamo-db-recovery-point-created.policy.hcl"]
}

inputs {
  dynamo-db-recovery-point-created-resource_tags = {
    Env  = "prod"
    Team = "data"
  }
}

# FAIL: carries every filter tag with equal values (plus an extra tag), in scope and has no backup plan
resource "aws_dynamodb_table" "all_filter_tags_match_fail" {
  expect_failure = true
  attrs = {
    name                   = "tag-all-match-table"
    hash_key               = "id"
    attribute              = [{ name = "id", type = "S" }]
    billing_mode           = "PAY_PER_REQUEST"
    point_in_time_recovery = [{ enabled = false }]
    arn                    = "arn:aws:dynamodb:us-east-1:111111111111:table/tag-all-match-table"
    tags = {
      Env   = "prod"
      Team  = "data"
      Owner = "x"
    }
  }
}

# PASS: only one of the two filter tags matches, so the table is out of scope
resource "aws_dynamodb_table" "one_filter_tag_matches_skipped" {
  attrs = {
    name                   = "tag-one-match-table"
    hash_key               = "id"
    attribute              = [{ name = "id", type = "S" }]
    billing_mode           = "PAY_PER_REQUEST"
    point_in_time_recovery = [{ enabled = false }]
    arn                    = "arn:aws:dynamodb:us-east-1:111111111111:table/tag-one-match-table"
    tags = {
      Env  = "prod"
      Team = "ops"
    }
  }
}

# PASS: only a subset of the filter tags is present, so the table is out of scope
resource "aws_dynamodb_table" "subset_of_filter_tags_skipped" {
  attrs = {
    name                   = "tag-subset-table"
    hash_key               = "id"
    attribute              = [{ name = "id", type = "S" }]
    billing_mode           = "PAY_PER_REQUEST"
    point_in_time_recovery = [{ enabled = false }]
    arn                    = "arn:aws:dynamodb:us-east-1:111111111111:table/tag-subset-table"
    tags = {
      Env = "prod"
    }
  }
}

# PASS: no tags at all, so the table is out of scope
resource "aws_dynamodb_table" "no_tags_skipped" {
  attrs = {
    name                   = "tag-none-table"
    hash_key               = "id"
    attribute              = [{ name = "id", type = "S" }]
    billing_mode           = "PAY_PER_REQUEST"
    point_in_time_recovery = [{ enabled = false }]
    arn                    = "arn:aws:dynamodb:us-east-1:111111111111:table/tag-none-table"
    tags                   = {}
  }
}
