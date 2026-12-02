# Copyright IBM Corp. 2026

policytest {
  targets = ["network-firewall-policy-default-action-full-packets.policy.hcl"]
}

inputs {
  statelessDefaultActions = ["aws:drop"]
}

# FAIL: the input must stay the supported list because this control is not customizable
resource "aws_networkfirewall_firewall_policy" "fail_unsupported_input" {
  expect_failure = true
  attrs = {
    name = "compliant-policy-drop"
    firewall_policy = [
      {
        stateless_default_actions          = ["aws:drop"]
        stateless_fragment_default_actions = ["aws:drop"]
      }
    ]
  }
}
