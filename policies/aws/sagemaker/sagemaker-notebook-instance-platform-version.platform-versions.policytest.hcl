# Copyright IBM Corp. 2026

policytest {
  targets = ["sagemaker-notebook-instance-platform-version.policy.hcl"]
}

inputs {
  supported_platform_identifier_versions = ["notebook-al2-v3", "notebook-al2023-v1"]
}

# PASS: platform is the second listed version
resource "aws_sagemaker_notebook_instance" "pass_second_listed_platform" {
  attrs = {
    name                = "second-listed-notebook"
    role_arn            = "arn:aws:iam::123456789012:role/SageMakerRole"
    instance_type       = "ml.t3.medium"
    platform_identifier = "notebook-al2023-v1"
  }
}

# FAIL: platform is not in the list
resource "aws_sagemaker_notebook_instance" "fail_unlisted_platform" {
  expect_failure = true
  attrs = {
    name                = "unlisted-notebook"
    role_arn            = "arn:aws:iam::123456789012:role/SageMakerRole"
    instance_type       = "ml.t3.medium"
    platform_identifier = "notebook-al2-v9"
  }
}
