# Copyright IBM Corp. 2026

policytest {
  targets = ["ec2-restricted-common-ports.policy.hcl"]
}

inputs {
  blocked_ports = [9999, 8500]
}

# FAIL: first custom blocked port is open to the world
resource "aws_vpc_security_group_ingress_rule" "fail_first_custom_port" {
  expect_failure = true
  attrs = {
    security_group_id = "sg-12345678"
    ip_protocol       = "tcp"
    from_port         = 9999
    to_port           = 9999
    cidr_ipv4         = "0.0.0.0/0"
  }
}

# FAIL: second custom blocked port is inside an open range
resource "aws_vpc_security_group_ingress_rule" "fail_second_custom_port_in_range" {
  expect_failure = true
  attrs = {
    security_group_id = "sg-12345678"
    ip_protocol       = "tcp"
    from_port         = 8400
    to_port           = 8600
    cidr_ipv4         = "0.0.0.0/0"
  }
}

# FAIL: ports in the built-in high-risk list stay blocked
resource "aws_vpc_security_group_ingress_rule" "fail_builtin_port_still_blocked" {
  expect_failure = true
  attrs = {
    security_group_id = "sg-12345678"
    ip_protocol       = "tcp"
    from_port         = 22
    to_port           = 22
    cidr_ipv4         = "0.0.0.0/0"
  }
}

# PASS: port that is neither custom nor built-in
resource "aws_vpc_security_group_ingress_rule" "pass_unlisted_port" {
  attrs = {
    security_group_id = "sg-12345678"
    ip_protocol       = "tcp"
    from_port         = 8000
    to_port           = 8000
    cidr_ipv4         = "0.0.0.0/0"
  }
}

# PASS: custom blocked port from a restricted CIDR
resource "aws_vpc_security_group_ingress_rule" "pass_custom_port_restricted_cidr" {
  attrs = {
    security_group_id = "sg-12345678"
    ip_protocol       = "tcp"
    from_port         = 9999
    to_port           = 9999
    cidr_ipv4         = "10.0.0.0/16"
  }
}
