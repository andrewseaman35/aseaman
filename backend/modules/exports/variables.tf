variable "env" {
  type        = string
  description = "website environment"
}

variable "cognito_user_pool_client_id" {
  type = string
}

variable "cognito_user_pool_id" {
  type = string
}

variable "cognito_identity_pool_id" {
  type = string
}

variable "budget_file_job_lambda_arn" {
  type    = string
  default = null
}

variable "budget_file_job_prefix" {
  type    = string
  default = null
}