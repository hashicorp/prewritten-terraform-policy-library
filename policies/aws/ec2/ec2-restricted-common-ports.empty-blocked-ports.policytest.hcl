# Copyright IBM Corp. 2026

policytest {
  targets = ["ec2-restricted-common-ports.policy.hcl"]
}

inputs {
  blocked_ports = []
}

# FAIL: the built-in high-risk ports stay blocked when the input list is empty
resource "aws_vpc_security_group_ingress_rule" "fail_builtin_port_still_blocked" {
  expect_failure = true
  attrs = {
    security_group_id = "sg-12345678"
    ip_protocol       = "tcp"
    from_port         = 3389
    to_port           = 3389
    cidr_ipv4         = "0.0.0.0/0"
  }
}

# PASS: port that is not in the built-in list
resource "aws_vpc_security_group_ingress_rule" "pass_unlisted_port" {
  attrs = {
    security_group_id = "sg-12345678"
    ip_protocol       = "tcp"
    from_port         = 8000
    to_port           = 8000
    cidr_ipv4         = "0.0.0.0/0"
  }
}
