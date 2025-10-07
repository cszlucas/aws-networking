# It works with zip files like we live in the year 2000.
resource "aws_lambda_function" "s3_write_hello_world" {
  function_name = "lambda-s3-writer"
  role          = aws_iam_role.lambda_exec.arn
  handler       = "lambda_function_payload.lambda_handler" #Function entrypoint in your code.
  runtime       = "python3.9" #Runtime environment for the Lambda function.

  filename = "lambda_function_payload.zip"
  environment {
    variables = {
      BUCKET_NAME = aws_s3_bucket.s3_bucket.bucket
    }
  }

}
