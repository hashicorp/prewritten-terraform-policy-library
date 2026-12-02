# Copyright IBM Corp. 2026

policytest {
  targets = ["redshift-default-admin-check.policy.hcl"]
}

# With the default input (["awsuser"]) any username other than "awsuser" is accepted
resource "aws_redshift_cluster" "pass_custom_username_with_default_input" {
  attrs = {
    cluster_identifier = "cluster-custom"
    node_type          = "dc2.large"
    master_username    = "dbadmin"
    database_name      = "mydb"
  }
}
