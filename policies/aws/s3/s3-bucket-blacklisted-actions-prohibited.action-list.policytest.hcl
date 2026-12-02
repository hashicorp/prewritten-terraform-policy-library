# Copyright IBM Corp. 2026

policytest {
  targets = ["s3-bucket-blacklisted-actions-prohibited.policy.hcl"]
}

inputs {
  blacklisted_action_pattern = ["s3:GetObject", "s3:PutObject"]
}

# PASS: an action from the default list is allowed when it is not in the custom list
resource "aws_s3_bucket_policy" "pass_default_action_not_in_custom_list" {
  attrs = {
    bucket = "bucket-default-action"
    policy = <<EOT
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Principal": "*",
      "Action": "s3:PutBucketPolicy",
      "Resource": "arn:aws:s3:::bucket-default-action"
    }
  ]
}
EOT
  }
}

# FAIL: first listed action granted to a wildcard principal
resource "aws_s3_bucket_policy" "fail_first_listed_action" {
  expect_failure = true
  attrs = {
    bucket = "bucket-get-object"
    policy = <<EOT
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Principal": "*",
      "Action": "s3:GetObject",
      "Resource": "arn:aws:s3:::bucket-get-object/*"
    }
  ]
}
EOT
  }
}

# FAIL: second listed action granted to a wildcard principal
resource "aws_s3_bucket_policy" "fail_second_listed_action" {
  expect_failure = true
  attrs = {
    bucket = "bucket-put-object"
    policy = <<EOT
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Principal": "*",
      "Action": "s3:PutObject",
      "Resource": "arn:aws:s3:::bucket-put-object/*"
    }
  ]
}
EOT
  }
}
