# Copyright IBM Corp. 2026

policytest {
  targets = ["cloudtrail-s3-dataevents-enabled.policy.hcl"]
}

# The default (empty list) requires data events for all S3 buckets.
# FAIL: the only trail logs data events for a single bucket
resource "aws_cloudtrail" "fail_single_bucket_with_default_input" {
  expect_failure = true
  attrs = {
    name           = "trail-single-bucket"
    s3_bucket_name = "trail-logs-bucket"
    enable_logging = true
    event_selector = [{
      read_write_type = "All"
      data_resource = [{
        type   = "AWS::S3::Object"
        values = ["arn:aws:s3:::bucket-a/"]
      }]
    }]
  }
}
