resource "aws_cloudwatch_metric_alarm" "lambda_invocation_alarm" {
  alarm_name          = "high-lambda-invocations"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 1
  period              = 300  # 5 minutes
  threshold           = 100
  statistic           = "Sum"
  namespace           = "AWS/Lambda"
  metric_name         = "Invocations"

  dimensions = {
    FunctionName = aws_lambda_function.s3_write_hello_world.function_name
  }

  alarm_description   = "Alarm when Lambda is invoked more than 100 times in 5 minutes"
  treat_missing_data  = "notBreaching"
}


resource "aws_cloudwatch_dashboard" "main" {
  dashboard_name = "my-dashboard"

  dashboard_body = jsonencode({
    widgets = [
      {
        type   = "metric"
        x      = 0
        y      = 0
        width  = 12
        height = 6

        properties = {
          metrics = [
            [
              "AWS/EC2",
              "CPUUtilization",
              "InstanceId",
              "i-012345"
            ]
          ]
          period = 300
          stat   = "Average"
          region = "us-east-1"
          title  = "EC2 Instance CPU"
        }
      },
      {
        type   = "text"
        x      = 0
        y      = 7
        width  = 3
        height = 3

        properties = {
          markdown = "Hello world"
        }
      }
    ]
  })
}
