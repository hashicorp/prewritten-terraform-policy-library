# Copyright IBM Corp. 2026

policytest {
  targets = ["fsx-ontap-deployment-type-check.policy.hcl"]
}

inputs {
  ontap_deployment_types = ["MULTI_AZ_1"]
}

# PASS: deployment type is in the list
resource "aws_fsx_ontap_file_system" "pass_listed_deployment_type" {
  attrs = {
    storage_capacity    = 1024
    subnet_ids          = ["test_subnet_1"]
    deployment_type     = "MULTI_AZ_1"
    throughput_capacity = 512
    preferred_subnet_id = "test_subnet_1"
  }
}

# FAIL: MULTI_AZ_2 is not in the list
resource "aws_fsx_ontap_file_system" "fail_unlisted_deployment_type" {
  expect_failure = true
  attrs = {
    storage_capacity    = 1024
    subnet_ids          = ["test_subnet_1"]
    deployment_type     = "MULTI_AZ_2"
    throughput_capacity = 512
    preferred_subnet_id = "test_subnet_1"
  }
}
