# Copyright IBM Corp. 2026

policytest {
  targets = ["network-firewall-policy-default-action-full-packets.policy.hcl"]
}

inputs {
  statelessDefaultActions = ["aws:forward_to_sfe", "aws:drop"]
}

# PASS: the supported actions are accepted in either order
resource "aws_networkfirewall_firewall_policy" "pass_reordered_input" {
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
