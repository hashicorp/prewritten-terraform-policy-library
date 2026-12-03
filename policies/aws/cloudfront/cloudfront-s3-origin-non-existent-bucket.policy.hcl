# Copyright IBM Corp. 2026

# CloudFront distributions should not point to non-existent S3 origins

policy {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 6.65.0, < 7.0.0"
    }
  }
}

input "cloudfront-s3-origin-non-existent-bucket-enforcement-level" {
  type = string
  default = "advisory"
}

locals {
  # Buckets managed in this plan exist (or will exist) once the run is applied.
  managed_bucket_names = [
    for bucket in core::getresources("aws_s3_bucket", {}) : core::try(bucket.bucket, "")
  ]
}

resource_policy "aws_cloudfront_distribution" "no_nonexistent_s3_origins" {
  enforcement_level = input.cloudfront-s3-origin-non-existent-bucket-enforcement-level

  locals {
    # S3 REST and website endpoints, for example:
    #   my-bucket.s3.amazonaws.com
    #   my-bucket.s3.us-east-1.amazonaws.com
    #   my-bucket.s3-website-us-east-1.amazonaws.com
    # The capture group is the bucket name, which may itself contain dots.
    s3_domain_pattern = "^(.+?)\\.s3(?:[.-][a-z0-9-]+){0,2}\\.amazonaws\\.com$"

    s3_origin_buckets = [
      for origin in core::try(attrs.origin, []) :
      core::regexall(local.s3_domain_pattern, core::lower(core::try(origin.domain_name, "")))[0][0]
      if core::length(core::regexall(local.s3_domain_pattern, core::lower(core::try(origin.domain_name, "")))) > 0
    ]

    # Buckets not managed in this plan are looked up through the AWS provider.
    # A lookup that returns nothing means the bucket does not exist.
    missing_buckets = [
      for name in local.s3_origin_buckets : name
      if (core::contains(local.managed_bucket_names, name) ? false :
          core::try(core::getdatasource("aws_s3_bucket", { bucket = name }).arn, "") == "")
    ]
  }

  # Only evaluate distributions that have S3 origins
  filter = core::length(local.s3_origin_buckets) > 0

  enforce {
    condition     = core::length(local.missing_buckets) == 0
    error_message = "CloudFront distribution points to non-existent S3 origin bucket(s): ${core::join(", ", local.missing_buckets)}. A third party could create these buckets and serve content through the distribution."
  }
}
