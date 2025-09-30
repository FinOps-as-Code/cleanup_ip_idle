output "eip_cleanup_function_arn" {
  value       = aws_lambda_function.eip_cleanup_function.arn
  description = "ARN da função Lambda que remove Elastic IPs desanexados"
}

output "lambda_code_bucket_name" {
  value       = aws_s3_bucket.bucket_s3.id
  description = "Nome do bucket S3 para o código da Lambda"
}

output "eip_cleanup_function_name" {
  value       = aws_lambda_function.eip_cleanup_function.function_name
  description = "Função Lambda que percorre o ambiente identificando os Elastic Ips desatachados"
}
