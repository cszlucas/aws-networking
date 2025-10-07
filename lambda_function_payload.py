import json
import boto3
import os
import logging

logger = logging.getLogger()
logger.setLevel(logging.INFO)

def lambda_handler(event, context):
    s3 = boto3.client('s3')
    bucket = os.environ['BUCKET_NAME']
    response = s3.put_object(
        Bucket=bucket,
        Key='hello-from-lambda.txt',
        Body='This file was written by Lambda!'
    )
    logger.info("PutObject response: %s", response)
    return {
        'statusCode': 200,
        'body': json.dumps('File written to S3!')
    }

