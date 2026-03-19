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

#2 Create API Gateway (HTTP API - API Gateway v2)
resource "aws_apigatewayv2_api" "api_gateway" {
    name          = "http_lambda_api"
    protocol_type = "HTTP"
    description = "API Gateway for Lambda function"
}

resource "aws_apigatewayv2_integration" "lambda_integration" {
    api_id                 = aws_apigatewayv2_api.api_gateway.id
    integration_type       = "AWS_PROXY"
    integration_uri        = aws_lambda_function.python_env_lambda.invoke_arn
    payload_format_version = "2.0"
}

resource "aws_apigatewayv2_route" "default_route" {
    api_id    = aws_apigatewayv2_api.api_gateway.id
    route_key = "GET /example"
    target    = "integrations/${aws_apigatewayv2_integration.lambda_integration.id}"
}

resource "aws_apigatewayv2_stage" "default_stage" {
    api_id      = aws_apigatewayv2_api.api_gateway.id
    name        = "$default"
    auto_deploy = true
}

resource "aws_lambda_permission" "api_gateway_invoke" {
    statement_id  = "AllowAPIGatewayInvoke"
    action        = "lambda:InvokeFunction"
    function_name = aws_lambda_function.python_env_lambda.function_name
    principal     = "apigateway.amazonaws.com"
    source_arn    = "${aws_apigatewayv2_api.api_gateway.execution_arn}/*/*"
}

output "api_gateway_url" {
    value = aws_apigatewayv2_stage.default_stage.invoke_url
}