## Informações do Bucket ##
variable "bucket_name" {
  type        = string
  description = "Nome do bucket"
  default     = "fac.lambda.eip-cleanup"
}

## Informações referentes ao arquivo zip
variable "eip_cleanup_python_path" {
  type        = string
  description = "Caminho do arquivo Python da função Lambda de exclusão de Elastic IP não anexados"
  default     = "../eip_cleanup.py"
}

variable "eip_cleanup_zip_name" {
  type        = string
  description = "Caminho do arquivo Python da função Lambda de exclusão de Elastic IP não anexados"
  default     = "eip_cleanup.zip"
}

## Informações do IAM ##
variable "iam_role_name" {
  type        = string
  description = "Nome da role IAM"
  default     = "fac.iam_role"
}

variable "iam_role_policy_name" {
  type        = string
  description = "Nome da policy IAM"
  default     = "fac.iam_role_policy"
}

## Informações da Lambda ##
variable "regions" {
  type        = list(string)
  description = "Regiões onde a lambda precisa verificar Elastic IPs não anexados"
  default     = ["us-east-1", "sa-east-1"]
}

variable "lambda_eip_cleanup_function" {
  type        = string
  description = "Nome da função Lambda"
  default     = "fac_lambda_eip_cleanup"
}

variable "eip_cleanup_handler" {
  type        = string
  description = "Função handler da lambda"
  default     = "eip_cleanup.handler"
}

variable "lambda_memory_size" {
  type        = number
  description = "Tamanho da memória da função Lambda"
  default     = 128
}

variable "lambda_timeout" {
  type        = number
  description = "Tempo de timeout da função Lambda"
  default     = 60
}

variable "lambda_runtime" {
  type        = string
  description = "Runtime da função Lambda"
  default     = "python3.12"
}

variable "eip_cleanup_zip_path" {
  type        = string
  description = "Caminho do arquivo zip da função Lambda"
  default     = "./eip_cleanup.zip"
}

## Informações de Tags ##
variable "tags" {
  type        = map(string)
  description = "Tags para os recursos"
  default = {
    application = "FaC-IaC"
    project     = "FaC-Project"
  }
}