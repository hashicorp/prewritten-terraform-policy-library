# Copyright IBM Corp. 2026

policytest {
  targets = ["elasticsearch-audit-logging-enabled.policy.hcl"]
}

inputs {
  cloudwatch_log_group_arn_list = [
    "arn:aws:logs:us-east-1:123456789012:log-group:/aws/elasticsearch/audit-a",
    "arn:aws:logs:us-east-1:123456789012:log-group:/aws/elasticsearch/audit-b",
  ]
}

# PASS: audit log group is the first listed ARN
resource "aws_elasticsearch_domain" "pass_first_listed_log_group" {
  attrs = {
    domain_name = "domain-first"
    log_publishing_options = [{
      log_type                 = "AUDIT_LOGS"
      enabled                  = true
      cloudwatch_log_group_arn = "arn:aws:logs:us-east-1:123456789012:log-group:/aws/elasticsearch/audit-a"
    }]
  }
}

# PASS: audit log group is the second listed ARN
resource "aws_elasticsearch_domain" "pass_second_listed_log_group" {
  attrs = {
    domain_name = "domain-second"
    log_publishing_options = [{
      log_type                 = "AUDIT_LOGS"
      enabled                  = true
      cloudwatch_log_group_arn = "arn:aws:logs:us-east-1:123456789012:log-group:/aws/elasticsearch/audit-b"
    }]
  }
}

# FAIL: audit log group is not in the list
resource "aws_elasticsearch_domain" "fail_unlisted_log_group" {
  expect_failure = true
  attrs = {
    domain_name = "domain-unlisted"
    log_publishing_options = [{
      log_type                 = "AUDIT_LOGS"
      enabled                  = true
      cloudwatch_log_group_arn = "arn:aws:logs:us-east-1:123456789012:log-group:/aws/elasticsearch/other"
    }]
  }
}
