# Copyright IBM Corp. 2026

policytest {
  targets = ["cloudfront-ssl-policy-check.policy.hcl"]
}

inputs {
  securityPolicies = ["TLSv1.2_2021"]
}

# FAIL: the input must stay the supported list because this control is not customizable
resource "aws_cloudfront_distribution" "fail_unsupported_input" {
  expect_failure = true
  attrs = {
    viewer_certificate = [{
      acm_certificate_arn            = "arn:aws:acm:us-east-1:123456789012:certificate/example"
      cloudfront_default_certificate = false
      minimum_protocol_version       = "TLSv1.2_2021"
      ssl_support_method             = "sni-only"
    }]
  }
}
