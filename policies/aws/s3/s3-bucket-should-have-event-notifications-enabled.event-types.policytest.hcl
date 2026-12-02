# Copyright IBM Corp. 2026

policytest {
  targets = ["s3-bucket-should-have-event-notifications-enabled.policy.hcl"]
}

inputs {
  eventTypes = ["s3:ObjectCreated:*", "s3:ObjectRemoved:*"]
}

# PASS: notification covers every listed event type
resource "aws_s3_bucket" "pass_all_event_types" {
  attrs = {
    id     = "bucket-all-events"
    bucket = "bucket-all-events"
  }
}

resource "aws_s3_bucket_notification" "all_events" {
  skip = true
  attrs = {
    bucket = "bucket-all-events"
    topic = [{
      topic_arn = "arn:aws:sns:us-east-1:123456789012:example-topic"
      events    = ["s3:ObjectCreated:*", "s3:ObjectRemoved:*"]
    }]
  }
}

# FAIL: notification covers only one of the listed event types
resource "aws_s3_bucket" "fail_one_event_type_missing" {
  expect_failure = true
  attrs = {
    id     = "bucket-one-event"
    bucket = "bucket-one-event"
  }
}

resource "aws_s3_bucket_notification" "one_event" {
  skip = true
  attrs = {
    bucket = "bucket-one-event"
    topic = [{
      topic_arn = "arn:aws:sns:us-east-1:123456789012:example-topic"
      events    = ["s3:ObjectCreated:*"]
    }]
  }
}
