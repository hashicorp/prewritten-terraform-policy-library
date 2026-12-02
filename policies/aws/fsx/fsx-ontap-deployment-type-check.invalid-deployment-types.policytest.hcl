# Copyright IBM Corp. 2026

policytest {
  targets = ["fsx-ontap-deployment-type-check.policy.hcl"]
}

inputs {
  ontap_deployment_types = ["MULTI_AZ_1", "SINGLE_AZ_1"]
}

# FAIL: the list contains a value that is not a Multi-AZ deployment type
resource "aws_fsx_ontap_file_system" "fail_single_az_in_input_list" {
  expect_failure = true
  attrs = {
    storage_capacity    = 1024
    subnet_ids          = ["test_subnet_1"]
    deployment_type     = "MULTI_AZ_1"
    throughput_capacity = 512
    preferred_subnet_id = "test_subnet_1"
  }
}
