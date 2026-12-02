# Copyright IBM Corp. 2026

policytest {
  targets = ["rds-instance-default-admin-check.policy.hcl"]
}

inputs {
  valid_instance_admin_usernames = ["dbadmin", "dbowner"]
}

# PASS: username is the first listed username
resource "aws_db_instance" "pass_first_listed_username" {
  attrs = {
    allocated_storage = 10
    engine            = "mysql"
    engine_version    = "8.0"
    instance_class    = "db.t3.micro"
    username          = "dbadmin"
  }
}

# PASS: username is the second listed username
resource "aws_db_instance" "pass_second_listed_username" {
  attrs = {
    allocated_storage = 10
    engine            = "mysql"
    engine_version    = "8.0"
    instance_class    = "db.t3.micro"
    username          = "dbowner"
  }
}

# FAIL: custom username that is not in the list
resource "aws_db_instance" "fail_unlisted_username" {
  expect_failure = true
  attrs = {
    allocated_storage = 10
    engine            = "mysql"
    engine_version    = "8.0"
    instance_class    = "db.t3.micro"
    username          = "someoneelse"
  }
}
