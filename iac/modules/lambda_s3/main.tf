# Criação do Bucket S3
resource "aws_s3_bucket" "bucket_s3" {
  bucket = var.bucket_name

  force_destroy = true

  tags = merge(var.tags, {
    name = "fac-lambda-bucket"
  })
}

resource "aws_s3_bucket_versioning" "bucket_versioning" {
  bucket = aws_s3_bucket.bucket_s3.id

  versioning_configuration {
    status = "Enabled"
  }
}

# Criação da "pasta" lambda dentro do bucket
resource "aws_s3_object" "lambda_folder" {
  bucket = aws_s3_bucket.bucket_s3.bucket
  key    = "lambda/"

}

# Zipando arquivo python delete ebs
data "archive_file" "eip_cleanup_zip" {
  type        = "zip"
  source_file = var.eip_cleanup_python_path
  output_path = var.eip_cleanup_zip_path
}

# Upload dos scripts Python para a pasta "lambda" no Bucket S3
resource "aws_s3_object" "eip_cleanup_file" {
  bucket = aws_s3_bucket.bucket_s3.id
  key    = "lambda/${var.eip_cleanup_zip_name}"
  source = var.eip_cleanup_zip_path
  etag   = filemd5(var.eip_cleanup_zip_path)

  depends_on = [aws_s3_object.lambda_folder]
}

# Criação da Role IAM para a função Lambda
resource "aws_iam_role" "iam_role" {
  name = var.iam_role_name

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "lambda.amazonaws.com"
        }
      },
    ]
  })

  tags = merge(var.tags, {
    name = "fac-iam-role"
  })
}

#Criação da Policy IAM
resource "aws_iam_role_policy" "iam_role_policy" {
  name = var.iam_role_policy_name
  role = aws_iam_role.iam_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = [
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents"
        ],
        Effect   = "Allow",
        Resource = "arn:aws:logs:${data.aws_region.current.name}:${data.aws_caller_identity.current.account_id}:*"
      },
      {
        Action = [
          "ec2:AllocateAddress",
          "ec2:ReleaseAddress",
          "ec2:DescribeAddresses",
          "ec2:AssociateAddress",
          "ec2:DisassociateAddress",
          "ec2:DescribeTags",
        ],
        Effect   = "Allow",
        Resource = "*"
      },
      {
        Action = [
          "s3:ListBucket",
          "s3:PutObject",
          "s3:GetObject",
        ],
        Effect = "Allow",
        Resource = [aws_s3_bucket.bucket_s3.arn,
          "${aws_s3_bucket.bucket_s3.arn}/*"
        ]
      }
    ]
  })
}

# Criação das Funções Lambdas
resource "aws_lambda_function" "eip_cleanup_function" {
  function_name = var.lambda_eip_cleanup_function
  runtime       = var.lambda_runtime
  handler       = var.eip_cleanup_handler
  memory_size   = var.lambda_memory_size
  timeout       = var.lambda_timeout
  role          = aws_iam_role.iam_role.arn
  s3_bucket     = aws_s3_bucket.bucket_s3.id
  s3_key        = aws_s3_object.eip_cleanup_file.key

  environment {
    variables = {
      TARGET_BUCKET_S3 = aws_s3_bucket.bucket_s3.id
      TARGET_REGIONS   = jsonencode(var.regions)
    }
  }

  tags = merge(var.tags, {
    name = "tf-lambda"
  })

  depends_on = [
    aws_s3_object.eip_cleanup_file,
  ]
}

resource "aws_cloudwatch_event_rule" "daily_trigger" {
  name                = "daily_trigger"
  description         = "Executa a Lambda diariamente"
  schedule_expression = "cron(0 8 * * ? *)"
}

resource "aws_cloudwatch_event_target" "lambda_target" {
  rule      = aws_cloudwatch_event_rule.daily_trigger.name
  target_id = "lambdaTarget"
  arn       = aws_lambda_function.eip_cleanup_function.arn
}

resource "aws_lambda_permission" "allow_cloudwatch" {
  statement_id  = "AllowExecutionFromCloudWatch"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.eip_cleanup_function.function_name
  principal     = "events.amazonaws.com"
  source_arn    = aws_cloudwatch_event_rule.daily_trigger.arn
}

data "aws_region" "current" {}
data "aws_caller_identity" "current" {}

## Removendo os arquivos zips criados
resource "null_resource" "remove_zip_files" {
  provisioner "local-exec" {
    # Comando utilizado no Linux ou MacOS para remoção dos zips
    command = "rm -f ${data.archive_file.eip_cleanup_zip.output_path} "

    # Comando utilizado no Windows, para remoção dos zips:
    # command = "del ${data.archive_file.eip_cleanup_zip.output_path}"
  }

  depends_on = [
    aws_s3_object.eip_cleanup_file,
  ]
}