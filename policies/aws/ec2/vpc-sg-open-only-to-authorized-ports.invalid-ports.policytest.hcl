# Copyright IBM Corp. 2026

# Port list inputs that are rejected by the policy.

policytest {
  targets = ["vpc-sg-open-only-to-authorized-ports.policy.hcl"]
}

inputs {
  authorizedTcpPorts = [80, 70000]
  authorizedUdpPorts = [0]
}

# FAIL: a TCP port outside 1-65535 and a UDP port outside 1-65535 make the inputs invalid
resource "aws_vpc_security_group_ingress_rule" "fail_out_of_range_ports" {
  expect_failure = true
  attrs = {
    security_group_id = "sg-12345678"
    ip_protocol       = "tcp"
    from_port         = 80
    to_port           = 80
    cidr_ipv4         = "0.0.0.0/0"
  }
}
