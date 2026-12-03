# Copyright IBM Corp. 2026

# S3 general purpose bucket policies should restrict access to other AWS accounts

policy {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 6.65.0, < 7.0.0"
    }
  }
}

input "s3-bucket-blacklisted-actions-prohibited-enforcement-level" {
  type = string
  default = "advisory"
}

input "blacklisted_action_pattern" {
  type    = string
  default = "s3:DeleteBucketPolicy,s3:PutBucketAcl,s3:PutBucketPolicy,s3:PutEncryptionConfiguration,s3:PutObjectAcl"
}

locals {
  # Account that runs the plan, from the AWS provider. If the lookup fails this
  # is "", and every named account principal is then treated as cross-account.
  current_account_id = core::try(core::getdatasource("aws_caller_identity", {}).account_id, "")

  # Matches an account ID principal ("123456789012") or an IAM ARN
  # ("arn:aws:iam::123456789012:root"); the capture group is the account ID.
  account_principal_pattern = "^(?:arn:aws[a-z-]*:iam::)?([0-9]{12})(?::|$)"
}

resource_policy "aws_s3_bucket_policy" "s3-bucket-blacklisted-actions-prohibited" {
  enforcement_level = input.s3-bucket-blacklisted-actions-prohibited-enforcement-level
  locals {
    policy_doc          = core::jsondecode(attrs.policy)
    # Normalise blacklisted actions to lowercase for case-insensitive comparison.
    blacklisted_actions = [for a in core::split(",", input.blacklisted_action_pattern) : core::lower(a)]

    violating_statements = [
      for statement in core::try(local.policy_doc.Statement, []) : statement
      if core::try(statement.Effect, "") == "Allow" &&
      # Principal must be a wildcard or an account other than the current one
      (core::try(statement.Principal == "*", false) ||
       core::length([
         for p in core::try(core::flatten([statement.Principal.AWS]), []) : p
         if p == "*" ||
           core::try(core::regexall(local.account_principal_pattern, p)[0][0] != local.current_account_id, false)
       ]) > 0) &&
      # Action matching is case-insensitive (IAM actions are case-insensitive).
      # Normalise each action to lowercase before comparing against the blacklist.
      # Wildcard actions ("s3:*", "*") are also handled via exact match.
      # Regex metacharacters in action strings (other than "*") are NOT escaped here
      # because the default blacklisted_action_pattern contains no metacharacters.
      # If custom patterns with metacharacters are provided, wrap them in core::try.
      (core::length([
        for action in core::try(core::flatten([statement.Action]), []) : action
        if core::length([
          for blocked in local.blacklisted_actions : blocked
          if core::lower(action) == blocked ||
             action == "*" ||
             core::length(core::regexall(
               core::join(".*", core::split("*", core::lower(action))),
               blocked
             )) > 0
        ]) > 0
      ]) > 0)
    ]

    has_violation = core::length(local.violating_statements) > 0
  }

  enforce {
    condition     = !local.has_violation
    error_message = "S3 bucket policy allows blacklisted actions (${input.blacklisted_action_pattern}) for cross-account or wildcard principals. Review and remove any Allow statements granting these actions to external or wildcard principals."
  }
}
