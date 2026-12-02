# Copyright IBM Corp. 2026

policytest {
  targets = ["docdb-cluster-encrypted-in-transit.policy.hcl"]
}

inputs {
  excludeTlsParameters = ["disabled"]
}

# FAIL: the input must stay ["disabled", "enabled"] because this control is not customizable
resource "aws_docdb_cluster" "fail_unsupported_input" {
  expect_failure = true
  attrs = {
    cluster_identifier              = "secure-docdb-cluster"
    db_cluster_parameter_group_name = "secure-param-group"
    engine                          = "docdb"
  }
}

resource "aws_docdb_cluster_parameter_group" "secure_param_group" {
  attrs = {
    name   = "secure-param-group"
    family = "docdb5.0"
    parameter = [{
      name  = "tls"
      value = "tls1.2+"
    }]
  }
}
