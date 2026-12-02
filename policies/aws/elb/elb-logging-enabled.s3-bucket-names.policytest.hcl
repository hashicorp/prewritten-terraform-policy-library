# Copyright IBM Corp. 2026

policytest {
  targets = ["elb-logging-enabled.policy.hcl"]
}

inputs {
  s3_bucket_names = ["logs-bucket-a", "logs-bucket-b"]
}

# PASS: access logs bucket is the first listed bucket
resource "aws_elb" "pass_first_listed_bucket" {
  attrs = {
    name = "elb-first-bucket"
    access_logs = [{
      bucket  = "logs-bucket-a"
      enabled = true
    }]
  }
}

# PASS: access logs bucket is the second listed bucket
resource "aws_elb" "pass_second_listed_bucket" {
  attrs = {
    name = "elb-second-bucket"
    access_logs = [{
      bucket  = "logs-bucket-b"
      enabled = true
    }]
  }
}

# FAIL: access logs bucket is not in the list
resource "aws_elb" "fail_unlisted_bucket" {
  expect_failure = true
  attrs = {
    name = "elb-unlisted-bucket"
    access_logs = [{
      bucket  = "other-bucket"
      enabled = true
    }]
  }
}
