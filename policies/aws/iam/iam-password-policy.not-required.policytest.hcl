# Copyright IBM Corp. 2026

policytest {
  targets = ["iam-password-policy.policy.hcl"]
}

inputs {
  RequireUppercaseCharacters = false
  RequireLowercaseCharacters = false
  RequireSymbols             = false
  RequireNumbers             = false
}

# PASS: character requirements are not enforced when the inputs are false
resource "aws_iam_account_password_policy" "pass_no_character_requirements" {
  attrs = {
    require_uppercase_characters = false
    require_lowercase_characters = false
    require_symbols              = false
    require_numbers              = false
    minimum_password_length      = 8
    password_reuse_prevention    = 1
    max_password_age             = 90
  }
}

# FAIL: the length, reuse and age checks still apply
resource "aws_iam_account_password_policy" "fail_short_length_without_character_requirements" {
  expect_failure = true
  attrs = {
    require_uppercase_characters = false
    require_lowercase_characters = false
    require_symbols              = false
    require_numbers              = false
    minimum_password_length      = 6
    password_reuse_prevention    = 1
    max_password_age             = 90
  }
}
