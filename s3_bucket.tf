resource "aws_s3_bucket" "s3_bucket" {
  bucket = "my-lambda-networking-bucket"

  tags = {
    Name = "lambda-networking-bucket"
  }
}

