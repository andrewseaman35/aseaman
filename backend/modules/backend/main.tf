data "aws_region" "current" {}

data "aws_caller_identity" "current" {}

locals {
  aws_region     = data.aws_region.current.name
  aws_account_id = data.aws_caller_identity.current.account_id
}

/**************/
/*  REST API  */
/**************/
resource "aws_api_gateway_rest_api" "rest_api" {
  name = "aseaman-website-api-${var.deploy_env}"
}

module "salt_level_api" {
  count      = contains(var.enabled_apis, "salt_level") ? 1 : 0
  source     = "../serverless_api"
  zip_file   = "../../api/packages/salt_level_api.zip"
  api_name   = "salt_level-api"
  path_part  = "salt_level"
  deploy_env = var.deploy_env
  hostname   = var.hostname

  cognito_user_pool_arn = var.cognito_user_pool_arn
  cognito_user_pool_id  = var.cognito_user_pool_id

  rest_api_root_resource_id      = aws_api_gateway_rest_api.rest_api.root_resource_id
  rest_api_id                    = aws_api_gateway_rest_api.rest_api.id
  get_method_authorization       = "NONE"
  get_proxy_method_authorization = "NONE"
}

module "salt_level_api_iam_role_policy" {
  count      = contains(var.enabled_apis, "salt_level") ? 1 : 0
  source     = "../roles/salt_level"
  role       = module.salt_level_api[0].api_role_id
  deploy_env = var.deploy_env
  api_name   = "salt_level-api"
}

module "draw_jasper_api" {
  count      = contains(var.enabled_apis, "draw_jasper") ? 1 : 0
  source         = "../serverless_api"
  zip_file       = "../../api/packages/draw_jasper_api.zip"
  api_name       = "draw_jasper-api"
  path_part      = "draw_jasper"
  deploy_env     = var.deploy_env
  lambda_timeout = 30
  layers = ["arn:aws:lambda:us-east-1:560983357304:layer:opencv_python39:1"]

  cognito_user_pool_arn = var.cognito_user_pool_arn
  cognito_user_pool_id  = var.cognito_user_pool_id

  rest_api_root_resource_id       = aws_api_gateway_rest_api.rest_api.root_resource_id
  rest_api_id                     = aws_api_gateway_rest_api.rest_api.id
  get_method_authorization        = "NONE"
  post_method_authorization       = "NONE"
  get_proxy_method_authorization  = "NONE"
  post_proxy_method_authorization = "NONE"
}

module "draw_jasper_iam_role_policy" {
  count      = contains(var.enabled_apis, "draw_jasper") ? 1 : 0
  source     = "../roles/draw_jasper"
  role       = module.draw_jasper_api[0].api_role_id
  deploy_env = var.deploy_env
  api_name   = "draw_jasper-api"
}

module "compare_acnh_api" {
  count      = contains(var.enabled_apis, "compare_acnh") ? 1 : 0
  source     = "../serverless_api"
  zip_file   = "../../api/packages/compare_acnh_api.zip"
  api_name   = "compare_acnh-api"
  path_part  = "compare_acnh"
  deploy_env = var.deploy_env
  hostname   = var.hostname

  cognito_user_pool_arn = var.cognito_user_pool_arn
  cognito_user_pool_id  = var.cognito_user_pool_id

  rest_api_root_resource_id       = aws_api_gateway_rest_api.rest_api.root_resource_id
  rest_api_id                     = aws_api_gateway_rest_api.rest_api.id
  get_method_authorization        = "NONE"
  post_method_authorization       = "NONE"
  get_proxy_method_authorization  = "NONE"
  post_proxy_method_authorization = "NONE"
}

module "compare_acnh_iam_role_policy" {
  count      = contains(var.enabled_apis, "compare_acnh") ? 1 : 0
  source     = "../roles/compare_acnh"
  role       = module.compare_acnh_api[0].api_role_id
  deploy_env = var.deploy_env
  api_name   = "compare_acnh-api"
}

module "event_api" {
  count      = contains(var.enabled_apis, "event") ? 1 : 0
  source     = "../serverless_api"
  zip_file   = "../../api/packages/event_api.zip"
  api_name   = "event-api"
  path_part  = "event"
  deploy_env = var.deploy_env
  hostname   = var.hostname

  cognito_user_pool_arn = var.cognito_user_pool_arn
  cognito_user_pool_id  = var.cognito_user_pool_id

  rest_api_root_resource_id       = aws_api_gateway_rest_api.rest_api.root_resource_id
  rest_api_id                     = aws_api_gateway_rest_api.rest_api.id
  get_method_authorization        = "NONE"
  post_method_authorization       = "NONE"
  get_proxy_method_authorization  = "NONE"
  post_proxy_method_authorization = "NONE"
}

module "event_iam_role_policy" {
  count      = contains(var.enabled_apis, "event") ? 1 : 0
  source     = "../roles/event"
  role       = module.event_api[0].api_role_id
  deploy_env = var.deploy_env
  api_name   = "event-api"
}

module "mame_highscore_api" {
  count      = contains(var.enabled_apis, "mame_highscore") ? 1 : 0
  source     = "../serverless_api"
  zip_file   = "../../api/packages/mame_highscore_api.zip"
  api_name   = "mame_highscore-api"
  path_part  = "mame_highscore"
  deploy_env = var.deploy_env
  hostname   = var.hostname

  # Cold starts took 2-4 s at the 128 MB default and sometimes hit the 5 s timeout.
  lambda_timeout = 15
  memory_size    = 512

  cognito_user_pool_arn = var.cognito_user_pool_arn
  cognito_user_pool_id  = var.cognito_user_pool_id

  rest_api_root_resource_id      = aws_api_gateway_rest_api.rest_api.root_resource_id
  rest_api_id                    = aws_api_gateway_rest_api.rest_api.id
  get_method_authorization       = "NONE"
  get_proxy_method_authorization = "NONE"
}

module "mame_highscore_iam_role_policy" {
  count      = contains(var.enabled_apis, "mame_highscore") ? 1 : 0
  source     = "../roles/mame_highscore"
  role       = module.mame_highscore_api[0].api_role_id
  deploy_env = var.deploy_env
  api_name   = "mame_highscore-api"
}

module "chess_api" {
  count      = contains(var.enabled_apis, "chess") ? 1 : 0
  source     = "../serverless_api"
  zip_file   = "../../api/packages/chess_api.zip"
  api_name   = "chess-api"
  path_part  = "chess"
  deploy_env = var.deploy_env
  hostname   = var.hostname

  cognito_user_pool_arn = var.cognito_user_pool_arn
  cognito_user_pool_id  = var.cognito_user_pool_id

  rest_api_root_resource_id       = aws_api_gateway_rest_api.rest_api.root_resource_id
  rest_api_id                     = aws_api_gateway_rest_api.rest_api.id
  get_method_authorization        = "NONE"
  post_method_authorization       = "NONE"
  get_proxy_method_authorization  = "NONE"
  post_proxy_method_authorization = "NONE"
}

module "chess_iam_role_policy" {
  count      = contains(var.enabled_apis, "chess") ? 1 : 0
  source     = "../roles/chess"
  role       = module.chess_api[0].api_role_id
  deploy_env = var.deploy_env
  api_name   = "chess-api"
}

module "linker_api" {
  count      = contains(var.enabled_apis, "linker") ? 1 : 0
  source     = "../serverless_api"
  zip_file   = "../../api/packages/linker_api.zip"
  api_name   = "linker-api"
  path_part  = "linker"
  deploy_env = var.deploy_env
  hostname   = var.hostname

  cognito_user_pool_arn = var.cognito_user_pool_arn
  cognito_user_pool_id  = var.cognito_user_pool_id
  cognito_user_groups   = {
    "link-manager": {
      "description": "Create, update, delete links"
    }
  }

  rest_api_root_resource_id         = aws_api_gateway_rest_api.rest_api.root_resource_id
  rest_api_id                       = aws_api_gateway_rest_api.rest_api.id
  get_method_authorization          = "NONE"
  get_proxy_method_authorization    = "NONE"
}

module "linker_iam_role_policy" {
  count      = contains(var.enabled_apis, "linker") ? 1 : 0
  source     = "../roles/linker"
  role       = module.linker_api[0].api_role_id
  deploy_env = var.deploy_env
  api_name   = "linker-api"
}

module "budget_api" {
  count      = contains(var.enabled_apis, "budget") ? 1 : 0
  source     = "../serverless_api"
  zip_file   = "../../api/packages/budget_api.zip"
  api_name   = "budget-api"
  path_part  = "budget"
  deploy_env = var.deploy_env
  hostname   = var.hostname
  lambda_timeout = 30

  cognito_user_pool_arn = var.cognito_user_pool_arn
  cognito_user_pool_id  = var.cognito_user_pool_id
  cognito_user_groups   = {
    "budget-manager": {
      "description": "Access to managing budget files"
    }
  }

  rest_api_root_resource_id         = aws_api_gateway_rest_api.rest_api.root_resource_id
  rest_api_id                       = aws_api_gateway_rest_api.rest_api.id
}

module "budget_iam_role_policy" {
  count      = contains(var.enabled_apis, "budget") ? 1 : 0
  source     = "../roles/budget"
  role       = module.budget_api[0].api_role_id
  deploy_env = var.deploy_env
  api_name   = "budget-api"
}

module "splitomatic_api" {
  count      = contains(var.enabled_apis, "splitomatic") ? 1 : 0
  source     = "../serverless_api"
  zip_file   = "../../api/packages/splitomatic_api.zip"
  api_name   = "splitomatic-api"
  path_part  = "splitomatic"
  deploy_env = var.deploy_env
  hostname   = var.hostname
  lambda_timeout          = 30
  memory_size             = 512

  cognito_user_pool_arn = var.cognito_user_pool_arn
  cognito_user_pool_id  = var.cognito_user_pool_id

  rest_api_root_resource_id         = aws_api_gateway_rest_api.rest_api.root_resource_id
  rest_api_id                       = aws_api_gateway_rest_api.rest_api.id
  get_method_authorization       = "NONE"
  get_proxy_method_authorization = "NONE"
  post_method_authorization       = "NONE"
  post_proxy_method_authorization = "NONE"
}

module "splitomatic_iam_role_policy" {
  count      = contains(var.enabled_apis, "splitomatic") ? 1 : 0
  source     = "../roles/splitomatic"
  role       = module.splitomatic_api[0].api_role_id
  deploy_env = var.deploy_env
  api_name   = "splitomatic-api"
}

resource "aws_api_gateway_deployment" "api_gateway_deployment" {
  rest_api_id = aws_api_gateway_rest_api.rest_api.id

  triggers = {
    redeployment = sha1(jsonencode({
      salt_level_api     = try(module.salt_level_api[0].api_resource_module_ids, null)
      draw_jasper_api    = try(module.draw_jasper_api[0].api_resource_module_ids, null)
      compare_acnh_api   = try(module.compare_acnh_api[0].api_resource_module_ids, null)
      event_api          = try(module.event_api[0].api_resource_module_ids, null)
      mame_highscore_api = try(module.mame_highscore_api[0].api_resource_module_ids, null)
      chess_api          = try(module.chess_api[0].api_resource_module_ids, null)
      linker_api         = try(module.linker_api[0].api_resource_module_ids, null)
      budget_api         = try(module.budget_api[0].api_resource_module_ids, null)
      splitomatic_api    = try(module.splitomatic_api[0].api_resource_module_ids, null)
    }))
  }

  lifecycle {
    create_before_destroy = true
  }

  depends_on = [
    module.salt_level_api,
    module.draw_jasper_api,
    module.compare_acnh_api,
    module.event_api,
    module.mame_highscore_api,
    module.chess_api,
    module.linker_api,
    module.budget_api,
    module.splitomatic_api,
  ]
}

resource "aws_api_gateway_stage" "stage" {
  deployment_id = aws_api_gateway_deployment.api_gateway_deployment.id
  rest_api_id   = aws_api_gateway_rest_api.rest_api.id
  stage_name    = "test"
}

resource "aws_api_gateway_method_settings" "all" {
  rest_api_id = aws_api_gateway_rest_api.rest_api.id
  stage_name  = aws_api_gateway_stage.stage.stage_name
  method_path = "*/*"

  settings {
    metrics_enabled        = true
    logging_level          = "ERROR"
    throttling_rate_limit  = 100
    throttling_burst_limit = 200
  }
}

resource "aws_api_gateway_domain_name" "api_domain_name" {
  domain_name              = var.api_url
  regional_certificate_arn = "arn:aws:acm:${local.aws_region}:${local.aws_account_id}:certificate/${var.api_certificate_id}"

  endpoint_configuration {
    types = ["REGIONAL"]
  }
}

resource "aws_api_gateway_base_path_mapping" "mapping" {
  api_id      = aws_api_gateway_rest_api.rest_api.id
  stage_name  = aws_api_gateway_stage.stage.stage_name
  domain_name = aws_api_gateway_domain_name.api_domain_name.domain_name
}

resource "aws_route53_record" "api_dns_record" {
  name    = aws_api_gateway_domain_name.api_domain_name.domain_name
  type    = "A"
  zone_id = var.hosted_zone_id

  alias {
    evaluate_target_health = false
    name                   = aws_api_gateway_domain_name.api_domain_name.regional_domain_name
    zone_id                = aws_api_gateway_domain_name.api_domain_name.regional_zone_id
  }
}


/*******************/
/*  WEBSOCKET API  */
/*******************/
resource "aws_apigatewayv2_api" "websocket_api" {
  name                       = "aseaman-website-ws-api-${var.deploy_env}"
  protocol_type              = "WEBSOCKET"
  route_selection_expression = "$request.body.action"
}

module "chess_api_ws_iam_role_policy" {
  count      = contains(var.enabled_apis, "chess") ? 1 : 0
  source     = "../roles/chess"
  role       = module.chess_api[0].api_role_id
  deploy_env = var.deploy_env
  api_name   = "chess-ws-api"
}

module "chess_api_ws" {
  count      = contains(var.enabled_apis, "chess") ? 1 : 0
  source = "../websocket_api"
  zip_file = "../../api/packages/ws_api.zip"
  api_name = "chess-api-ws"
  path_part = "chess_ws"
  deploy_env = var.deploy_env
  hostname = var.hostname

  api_id = aws_apigatewayv2_api.websocket_api.id
  execution_arn = aws_apigatewayv2_api.websocket_api.execution_arn

  cognito_user_pool_arn = var.cognito_user_pool_arn
  cognito_user_pool_id  = var.cognito_user_pool_id
}

/**********/
/*  JOBS  */
/**********/

module "budget_file_job" {
  count       = contains(var.enabled_apis, "budget") ? 1 : 0
  source      = "../s3_lambda_function"
  zip_file    = "../../jobs/packages/budget_file.zip"
  job_name    = "budget_file"
  deploy_env  = var.deploy_env
  bucket_name = "aseaman-protected"
  bucket_arn  = "arn:aws:s3:::aseaman-protected"
  prefix      = "budget/uploads/${var.deploy_env}/"

  lambda_timeout = 30
}

module "budget_file_job_iam_role_policy" {
  count      = contains(var.enabled_apis, "budget") ? 1 : 0
  source     = "../roles/budget_file_job"
  role       = module.budget_file_job[0].job_role_id
  deploy_env = var.deploy_env
  job_name   = "budget_file"
}

output "budget_file_job_lambda_arn" {
  value = try(module.budget_file_job[0].lambda_function_arn, null)
}

output "budget_file_job_prefix" {
  value = try(module.budget_file_job[0].prefix, null)
}

/*********************************/
/*  count migration (enabled_apis) */
/*********************************/
moved {
  from = module.salt_level_api
  to   = module.salt_level_api[0]
}

moved {
  from = module.salt_level_api_iam_role_policy
  to   = module.salt_level_api_iam_role_policy[0]
}

moved {
  from = module.draw_jasper_api
  to   = module.draw_jasper_api[0]
}

moved {
  from = module.draw_jasper_iam_role_policy
  to   = module.draw_jasper_iam_role_policy[0]
}

moved {
  from = module.compare_acnh_api
  to   = module.compare_acnh_api[0]
}

moved {
  from = module.compare_acnh_iam_role_policy
  to   = module.compare_acnh_iam_role_policy[0]
}

moved {
  from = module.event_api
  to   = module.event_api[0]
}

moved {
  from = module.event_iam_role_policy
  to   = module.event_iam_role_policy[0]
}

moved {
  from = module.mame_highscore_api
  to   = module.mame_highscore_api[0]
}

moved {
  from = module.mame_highscore_iam_role_policy
  to   = module.mame_highscore_iam_role_policy[0]
}

moved {
  from = module.chess_api
  to   = module.chess_api[0]
}

moved {
  from = module.chess_iam_role_policy
  to   = module.chess_iam_role_policy[0]
}

moved {
  from = module.linker_api
  to   = module.linker_api[0]
}

moved {
  from = module.linker_iam_role_policy
  to   = module.linker_iam_role_policy[0]
}

moved {
  from = module.budget_api
  to   = module.budget_api[0]
}

moved {
  from = module.budget_iam_role_policy
  to   = module.budget_iam_role_policy[0]
}

moved {
  from = module.splitomatic_api
  to   = module.splitomatic_api[0]
}

moved {
  from = module.splitomatic_iam_role_policy
  to   = module.splitomatic_iam_role_policy[0]
}

moved {
  from = module.chess_api_ws_iam_role_policy
  to   = module.chess_api_ws_iam_role_policy[0]
}

moved {
  from = module.chess_api_ws
  to   = module.chess_api_ws[0]
}

moved {
  from = module.budget_file_job
  to   = module.budget_file_job[0]
}

moved {
  from = module.budget_file_job_iam_role_policy
  to   = module.budget_file_job_iam_role_policy[0]
}
