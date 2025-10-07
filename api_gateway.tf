# API Gateway is being used to expose your Lambda to the internet.
# This allows you to: Accept HTTP requests (e.g. POST /upload) and forward them to your Lambda.
# You do not need it if Lambda is triggered internally (like by S3 events, CloudWatch, or manually)

resource "aws_api_gateway_rest_api" "lambda_api" {
  name        = "lambda-api"
  description = "API Gateway for Lambda to S3"
}

# # Define Resource Path (e.g., /trigger)
resource "aws_api_gateway_resource" "trigger_resource" {
  rest_api_id = aws_api_gateway_rest_api.lambda_api.id
  parent_id   = aws_api_gateway_rest_api.lambda_api.root_resource_id
  path_part   = "trigger"
}

# Add POST Method
resource "aws_api_gateway_method" "post_method" {
  rest_api_id   = aws_api_gateway_rest_api.lambda_api.id
  resource_id   = aws_api_gateway_resource.trigger_resource.id
  http_method   = "POST"
  authorization = "NONE" #Anyone can call this endpoint
}

# Connects the API method (from above) to your Lambda function:
resource "aws_api_gateway_integration" "lambda_integration" {
  rest_api_id             = aws_api_gateway_rest_api.lambda_api.id
  resource_id             = aws_api_gateway_resource.trigger_resource.id
  http_method             = aws_api_gateway_method.post_method.http_method
  integration_http_method = "POST"
  type                    = "AWS_PROXY" #passes the full request (event + context) to your Lambda using the Lambda proxy integration
  uri                     = aws_lambda_function.s3_write_hello_world.invoke_arn
}

# Deploy the API
resource "aws_api_gateway_deployment" "api_deployment" {
  depends_on  = [aws_api_gateway_integration.lambda_integration]
  rest_api_id = aws_api_gateway_rest_api.lambda_api.id
}

resource "aws_api_gateway_stage" "api_gateway_stage" {
  deployment_id = aws_api_gateway_deployment.api_deployment.id
  rest_api_id   = aws_api_gateway_rest_api.lambda_api.id
  stage_name    = "dev"
}

# Grant Permission for API Gateway to Call Lambda
resource "aws_lambda_permission" "api_gateway_invoke" {
  statement_id  = "AllowAPIGatewayInvoke"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.s3_write_hello_world.function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${aws_api_gateway_rest_api.lambda_api.execution_arn}/*/*"
}

output "lambda-url" {
  value = aws_api_gateway_rest_api.lambda_api.execution_arn
}
