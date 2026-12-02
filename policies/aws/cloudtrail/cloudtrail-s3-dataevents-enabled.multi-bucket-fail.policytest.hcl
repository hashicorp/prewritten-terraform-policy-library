# Copyright IBM Corp. 2026

policytest {
  targets = ["cloudtrail-s3-dataevents-enabled.policy.hcl"]
}

inputs {
  cloudtrail-s3-dataevents-enabled-s3_bucket_names = ["bucket-a", "bucket-b"]
}

# FAIL: the only trail logs data events for one of the two listed buckets
resource "aws_cloudtrail" "fail_trail_covers_only_one_bucket" {
  expect_failure = true
  attrs = {
    name           = "trail-covers-one"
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
