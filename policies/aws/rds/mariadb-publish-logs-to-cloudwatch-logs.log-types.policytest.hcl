# Copyright IBM Corp. 2026

policytest {
  targets = ["mariadb-publish-logs-to-cloudwatch-logs.policy.hcl"]
}

inputs {
  log_mariadb_types = ["general", "slowquery"]
}

# PASS: every listed log type is exported
resource "aws_db_instance" "pass_all_listed_types_enabled" {
  attrs = {
    engine                          = "mariadb"
    engine_version                  = "10.6"
    instance_class                  = "db.t3.micro"
    enabled_cloudwatch_logs_exports = ["general", "slowquery"]
  }
}

# FAIL: only one of the listed log types is exported
resource "aws_db_instance" "fail_one_listed_type_missing" {
  expect_failure = true
  attrs = {
    engine                          = "mariadb"
    engine_version                  = "10.6"
    instance_class                  = "db.t3.micro"
    enabled_cloudwatch_logs_exports = ["general"]
  }
}
