import json
import os

VAR_NAME = os.environ.get("VAR_NAME", "")

def lambda_handler(event, context):
    return {
        'statusCode': 200,
        'headers': {
            'Content-Type': 'application/json'
        },
        'body': json.dumps({
            'message': 'This is a python lambda deployed with Api Gateway and Terraform!',
            'data': VAR_NAME
        })
    }