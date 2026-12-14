# Copyright IBM Corp. 2026

# Security groups should not allow unrestricted access to ports with high risk

policy {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 6.65.0, < 7.0.0"
    }
  }
}

input "ec2-restricted-common-ports-enforcement-level" {
  type = string
  default = "advisory"
}

input "blocked_ports" {
    type = list(number)
    default = [20, 21, 3389, 3306, 4333]
    description = "Blocked TCP port numbers, checked in addition to the built-in list of high-risk ports. The defaults correspond to FTP data (20), FTP control (21), RDP (3389), MySQL (3306) and a port relevant for your environment (4333)."
}

resource_policy "aws_vpc_security_group_ingress_rule" "no_unrestricted_high_risk_ports" {
  enforcement_level = input.ec2-restricted-common-ports-enforcement-level
  locals {
    blocked_ports_list = [20, 21, 22, 23, 25, 110, 135, 143, 445, 1433, 1434, 3000, 3306, 3389, 4333, 5000, 5432, 5500, 5601, 8080, 8088, 8888, 9200, 9300]

    # Check if rule allows unrestricted access
    is_unrestricted = (
      core::try(attrs.cidr_ipv4, "") == "0.0.0.0/0" ||
      core::try(attrs.cidr_ipv6, "") == "::/0"
    )

    from_port = core::try(attrs.from_port, 0)
    to_port = core::try(attrs.to_port, 65535)
    protocol = core::try(attrs.ip_protocol, "-1")

    exposed_ports_check = [
      for port in local.blocked_ports_list : port
      if (local.from_port <= port && local.to_port >= port)
    ]
    exposed_custom_ports = [
      for port in input.blocked_ports : port
      if (local.from_port <= port && local.to_port >= port)
    ]
    exposes_high_risk_port = (core::length(local.exposed_ports_check) > 0) || (core::length(local.exposed_custom_ports) > 0)
    is_invalid_condition = local.protocol == "-1" || local.exposes_high_risk_port
  }

  enforce {
    condition = !(local.is_unrestricted && local.is_invalid_condition)
    error_message = "Security group ingress rule allows unrestricted access to high-risk ports"
  }
}
