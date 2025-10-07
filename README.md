# AWS Networking and Serverless Project

This project demonstrates AWS networking concepts through a practical implementation of a multi-tier architecture with EC2, Lambda, API Gateway, and S3 integration.

## Project Overview

This repository contains Terraform code for deploying and configuring AWS resources to understand networking concepts and serverless integration. The project follows a progressive approach, building from basic networking to advanced serverless patterns.

## Architecture Components

- **VPC with public and private subnets**
- **EC2 instance** running a simple web server
- **Lambda function** for serverless processing
- **API Gateway** for RESTful API endpoints
- **S3 bucket** for object storage
- **IAM roles** for secure service access
- **CloudWatch** for monitoring and logging

## Implementation Steps

### Step 1: VPC and EC2 Setup

```bash
curl http://<public-ip>
```

This step establishes the foundation of our networking infrastructure:

✅ **Working VPC with public subnet** - Provides network isolation and internet connectivity  
✅ **Publicly accessible EC2 instance** - Serves as our web server  
✅ **Basic HTTP server** - Responds to curl requests  

> **Note:** The EC2 instance must be in a public subnet with appropriate security group rules to allow HTTP traffic.

### Step 2: Lambda and S3 Integration

This step introduces serverless computing with Lambda:

- Lambda function will write a file (`hello-from-lambda.txt`) to S3
- IAM role grants Lambda permission to access S3
- Sets up the foundation for serverless processing

**Key Components:**
- Lambda function configuration
- S3 bucket for object storage
- IAM role with appropriate permissions

### Step 3: API Gateway Integration

This step connects our Lambda function to the outside world:

- EC2 sends HTTP requests to API Gateway
- API Gateway triggers Lambda function
- Lambda writes test file to S3 bucket
- IAM role grants necessary permissions

**Implementation Details:**
- Lambda function configured to respond to HTTP requests
- S3 write operations from Lambda
- Proper IAM permissions setup

### Step 4: API Gateway Deployment

This step exposes our Lambda function through a RESTful API:

- Creates a REST API (HTTP-based)
- Defines a resource path (e.g., `/trigger`)
- Sets up a POST method to invoke Lambda
- `https://<rest_api_id>.execute-api.<region>.amazonaws.com/<stage>/<resource_path>`

**Testing the API (found from api gateway, api settings):**
```bash
curl -X POST https://vkmsk8qrl5.execute-api.us-east-1.amazonaws.com/dev/trigger
```

Expected response: `"File written to S3!"`

If you want to make the API private? You want to use Cognito / IAM auth

Idea create website where peeps can put in info (not held in db) and invoke a lambda? Or do a similar process? Pretend I'm teaching team how to use lambda.

### Step 5: CloudWatch Logging

This step enhances observability with CloudWatch Logs:

- Attaches the AWS-managed policy `AWSLambdaBasicExecutionRole` to Lambda
- Updates Lambda code to include logging statements
- Enables monitoring of Lambda execution

What AWSLambdaBasicExecutionRole Does
📦 It includes permissions to:

Create log groups

Create log streams

Put log events into CloudWatch Logs

This allows your Lambda function to write logs, which you can see in the CloudWatch Logs console.

**Implementation:**
```terraform
policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
```

**Lambda Code Update:**
```python
logger.info("PutObject response: %s", response)
```

**Verification:**
1. Invoke the API: `curl -X POST https://your-api-url/dev/trigger`
2. Navigate to AWS Console → CloudWatch → Logs → Log groups
3. Find: `/aws/lambda/lambda-s3-writer`
4. Review the log stream for:
   - Incoming event details
   - S3 write response

### Step 6: EC2 Logging Enhancement

This step extends logging capabilities to the EC2 instance:

- Installs CloudWatch agent on EC2
- Configures log shipping to CloudWatch
- Creates IAM role for EC2 with CloudWatch permissions

**Implementation Tasks:**
1. Create IAM role for EC2 with CloudWatch permissions
2. Update EC2 user_data script to install and configure CloudWatch agent
3. Verify logs in CloudWatch console

### Step 7: Monitoring and Alerting

This step implements comprehensive monitoring:

#### CloudWatch Alarms

Create alarms for critical metrics:

```terraform
resource "aws_cloudwatch_metric_alarm" "lambda_errors" {
  # Lambda error alarm configuration
  dimensions = {
    FunctionName = aws_lambda_function.s3_writer.function_name
  }
}
```

Alternative: EC2 CPU Usage alarm

#### CloudWatch Dashboard

Create a custom dashboard for visualizing metrics:

```terraform
resource "aws_cloudwatch_dashboard" "main_dashboard" {
  properties = {
    metrics = [
      [ "AWS/EC2", "CPUUtilization", "InstanceId", aws_instance.web.id ]
    ],
    title = "EC2 CPU Utilization",
    stat = "Average",
    period = 60
  }
}
```

**Access Dashboard:** CloudWatch → Dashboards → system-dashboard

## Infrastructure as Code Options

This project uses Terraform, but you can explore other IaC options:

- **AWS CloudFormation** - Native AWS IaC solution using JSON/YAML templates
  - [Mastering AWS CloudFormation](https://imshakil.medium.com/mastering-aws-cloudformation-a-complete-breakdown-of-template-keywords-50d506ba2cb7)

- **AWS CDK (Cloud Development Kit)** - Define infrastructure using TypeScript, Python, Java, or Kotlin
  - Generates CloudFormation stacks

- **AWS SAM (Serverless Application Model)** - Extension of CloudFormation for serverless applications

- **Serverless Framework** - Framework specifically for AWS Lambda and serverless architectures
  - [Building Robust AWS Lambda Functions](https://petrlz63.medium.com/building-robust-aws-lambda-functions-with-cdk-node-js-and-esbuild-bundles-f53bb80c4f39)

## Advanced Extensions

Consider these enhancements to further develop your understanding:

- **VPC Private Subnet** - Move Lambda or EC2 backend services into private subnets for enhanced security
- **NAT Gateway** - Provide controlled internet access for resources in private subnets
- **API Gateway Authentication** - Implement API keys or JWT authentication
- **Event-Driven Architecture** - Configure S3 events to trigger Lambda functions
- **Cognito Authentication** - Add user authentication and authorization

## Learning Resources

The repository includes additional learning materials:

- **AWS Networking Concepts** - Fundamental networking principles in AWS
- **Hands-on Exercises** - Step-by-step guides for practical implementation
- **Architecture Diagrams** - Visual representations of the infrastructure
- **Cloud Engineering Roadmap** - Career development guidance
