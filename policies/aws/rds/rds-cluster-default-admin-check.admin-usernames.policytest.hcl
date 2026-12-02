# Copyright IBM Corp. 2026

policytest {
  targets = ["rds-cluster-default-admin-check.policy.hcl"]
}

inputs {
  valid_cluster_admin_usernames = ["dbadmin", "dbowner"]
}

# PASS: username is the first listed username
resource "aws_rds_cluster" "pass_first_listed_username" {
  attrs = {
    cluster_identifier = "aurora-first"
    engine             = "aurora-mysql"
    master_username    = "dbadmin"
    master_password    = "password123"
  }
}

# PASS: username is the second listed username
resource "aws_rds_cluster" "pass_second_listed_username" {
  attrs = {
    cluster_identifier = "aurora-second"
    engine             = "aurora-mysql"
    master_username    = "dbowner"
    master_password    = "password123"
  }
}

# FAIL: custom username that is not in the list
resource "aws_rds_cluster" "fail_unlisted_username" {
  expect_failure = true
  attrs = {
    cluster_identifier = "aurora-unlisted"
    engine             = "aurora-mysql"
    master_username    = "someoneelse"
    master_password    = "password123"
  }
}
