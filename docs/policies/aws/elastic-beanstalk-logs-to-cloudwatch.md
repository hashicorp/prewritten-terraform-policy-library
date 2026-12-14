# Elastic Beanstalk should stream logs to CloudWatch

| Provider            | Category |
| ------------------- | -------- |
| Amazon Web Services | Logging |

## Description

This control checks whether an Elastic Beanstalk environment is configured to send logs to CloudWatch Logs. The control fails if an Elastic Beanstalk environment isn't configured to send logs to CloudWatch Logs. Optionally, you can provide a custom value for the RetentionInDays parameter if you want the control to pass only if logs are retained for the specified number of days before expiration.

CloudWatch helps you collect and monitor various metrics for your applications and infrastructure resources. You can also use CloudWatch to configure alarm actions based on specific metrics. We recommend integrating Elastic Beanstalk with CloudWatch to get increased visibility into your Elastic Beanstalk environment. Elastic Beanstalk logs include the eb-activity.log, access logs from the environment nginx or Apache proxy server, and logs that are specific to an environment.

This rule is covered by the [elastic-beanstalk-logs-to-cloudwatch](https://github.com/hashicorp/prewritten-terraform-policy-library/blob/main/policies/aws/elasticbeanstalk/elastic-beanstalk-logs-to-cloudwatch.policy.hcl) policy.

## Parameters

| Parameter | Description | Type | Default | Constraints |
| --- | --- | --- | --- | --- |
| `retention_in_days` | Number of days to keep log events before expiration | `string` | `""` | `{ allowed_values: ["", "1", "3", "5", "7", "14", "30", "60", "90", "120", "150", "180", "365", "400", "545", "731", "1827", "3653"] }` |

## Policy Results

```bash
trace:
      # elastic-beanstalk-logs-to-cloudwatch.policytest.hcl...
      running
      # resource.aws_elastic_beanstalk_environment.pass_with_cloudwatch_logs_enabled...
      running
      # resource.aws_elastic_beanstalk_environment.pass_with_cloudwatch_logs_enabled...
      pass
      # resource.aws_elastic_beanstalk_environment.fail_without_cloudwatch_logs_configuration...
      running
      # resource.aws_elastic_beanstalk_environment.fail_without_cloudwatch_logs_configuration...
      pass
      # resource.aws_elastic_beanstalk_environment.fail_with_cloudwatch_logs_disabled...
      running
      # resource.aws_elastic_beanstalk_environment.fail_with_cloudwatch_logs_disabled...
      pass
      # resource.aws_elastic_beanstalk_environment.pass_with_valid_retention_period...
      running
      # resource.aws_elastic_beanstalk_environment.pass_with_valid_retention_period...
      pass
      # resource.aws_elastic_beanstalk_environment.fail_with_retention_input_mismatch...
      running
      # resource.aws_elastic_beanstalk_environment.fail_with_retention_input_mismatch...
      pass
      # resource.aws_elastic_beanstalk_environment.fail_with_invalid_retention_period...
      running
      # resource.aws_elastic_beanstalk_environment.fail_with_invalid_retention_period...
      pass
      # resource.aws_elastic_beanstalk_environment.fail_with_invalid_retention_input...
      running
      # resource.aws_elastic_beanstalk_environment.fail_with_invalid_retention_input...
      pass
      # resource.aws_elastic_beanstalk_environment.fail_with_only_other_settings...
      running
      # resource.aws_elastic_beanstalk_environment.fail_with_only_other_settings...
      pass
      # elastic-beanstalk-logs-to-cloudwatch.policytest.hcl...
      pass
```

---
