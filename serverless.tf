#1 create lambda function
data "archive_file" "lambda_zip_file" {
    type = "zip"
    source_file = "lambda/py_lambda.py"
    output_path = "lambda/py_lambda.zip"
}

resource "aws_iam_role" "lambda_role" {
    assume_role_policy = file("lambda-policy.json")
    name = "lambda_role"
}

resource "aws_iam_role_policy_attachment" "lambda_exec_role_attachment" {
    policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
    role = aws_iam_role.lambda_role.name
}

resource "aws_lambda_function" "python_env_lambda" {
    function_name = "ReadEvnFunction"
    filename = data.archive_file.lambda_zip_file.output_path
    role = aws_iam_role.lambda_role.arn
    handler = "py_lambda.lambda_handler"
    runtime = "python3.11"
    timeout = 30
    source_code_hash = data.archive_file.lambda_zip_file.output_base64sha256

    environment {
      variables = {
        VAR_NAME = "Lambda Terraform Api Gateway example"
      }
    }
}

#2 Create API Gateway
resource "aws_api_gateway_rest_api" "api_gateway" {
    name = "LambdaApiGateway"
}