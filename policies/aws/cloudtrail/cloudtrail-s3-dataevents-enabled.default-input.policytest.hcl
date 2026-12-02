# Copyright IBM Corp. 2026

policytest {
  targets = ["cloudtrail-s3-dataevents-enabled.policy.hcl"]
}

# The default (empty list) requires data events for all S3 buckets.
# PASS: the trail logs data events for all buckets
resource "aws_cloudtrail" "pass_all_buckets_with_default_input" {
  attrs = {
    name           = "trail-all-buckets"
    s3_bucket_name = "trail-logs-bucket"
    enable_logging = true
    event_selector = [{
      read_write_type = "All"
      data_resource = [{
        type   = "AWS::S3::Object"
        values = ["arn:aws:s3"]
      }]
    }]
  }
}
