# Copyright IBM Corp. 2026

policytest {
  targets = ["cloudtrail-s3-dataevents-enabled.policy.hcl"]
}

inputs {
  cloudtrail-s3-dataevents-enabled-s3_bucket_names = ["bucket-a", "bucket-b"]
}

# PASS: a single trail logs data events for every listed bucket
resource "aws_cloudtrail" "pass_trail_covers_both_buckets" {
  attrs = {
    name           = "trail-covers-both"
    s3_bucket_name = "trail-logs-bucket"
    enable_logging = true
    event_selector = [{
      read_write_type = "All"
      data_resource = [{
        type   = "AWS::S3::Object"
        values = ["arn:aws:s3:::bucket-a/", "arn:aws:s3:::bucket-b/"]
      }]
    }]
  }
}
