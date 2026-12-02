# Copyright IBM Corp. 2026

policytest {
  targets = ["redshift-default-admin-check.policy.hcl"]
}

inputs {
  valid_admin_usernames = ["dbadmin", "dbowner"]
}

# PASS: username is the first listed username
resource "aws_redshift_cluster" "pass_first_listed_username" {
  attrs = {
    cluster_identifier = "cluster-first"
    node_type          = "dc2.large"
    master_username    = "dbadmin"
    database_name      = "mydb"
  }
}

# PASS: username is the second listed username
resource "aws_redshift_cluster" "pass_second_listed_username" {
  attrs = {
    cluster_identifier = "cluster-second"
    node_type          = "dc2.large"
    master_username    = "dbowner"
    database_name      = "mydb"
  }
}

# FAIL: custom username that is not in the list
resource "aws_redshift_cluster" "fail_unlisted_username" {
  expect_failure = true
  attrs = {
    cluster_identifier = "cluster-unlisted"
    node_type          = "dc2.large"
    master_username    = "someoneelse"
    database_name      = "mydb"
  }
}
