# Copyright IBM Corp. 2026

policytest {
  targets = ["vpc-sg-open-only-to-authorized-ports.policy.hcl"]
}

inputs {
  authorizedTcpPorts = []
}

# FAIL: at least one authorized TCP port is required
resource "aws_vpc_security_group_ingress_rule" "fail_empty_tcp_port_list" {
  expect_failure = true
  attrs = {
    security_group_id = "sg-12345678"
    ip_protocol       = "tcp"
    from_port         = 443
    to_port           = 443
    cidr_ipv4         = "0.0.0.0/0"
  }
}
