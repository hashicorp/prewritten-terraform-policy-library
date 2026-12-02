# Copyright IBM Corp. 2026

policytest {
  targets = ["iam-password-policy.policy.hcl"]
}

inputs {
  RequireSymbols = false
}

# PASS: symbols are not required, the other characters classes still are
resource "aws_iam_account_password_policy" "pass_symbols_not_required" {
  attrs = {
    require_uppercase_characters = true
    require_lowercase_characters = true
    require_symbols              = false
    require_numbers              = true
    minimum_password_length      = 8
    password_reuse_prevention    = 1
    max_password_age             = 90
  }
}

# FAIL: numbers are still required
resource "aws_iam_account_password_policy" "fail_numbers_still_required" {
  expect_failure = true
  attrs = {
    require_uppercase_characters = true
    require_lowercase_characters = true
    require_symbols              = false
    require_numbers              = false
    minimum_password_length      = 8
    password_reuse_prevention    = 1
    max_password_age             = 90
  }
}
