variable "api_certificate_id" {
  type        = string
  description = "Certificate id for API"
  default     = "bc74e242-e6b1-4d85-9c7e-318c328340fb"
}

variable "deploy_env" {
  type        = string
  description = "environment to deploy to"
  default     = "live"
}

variable "hostname" {
  type        = string
  description = "site hostname"
  default     = "andrewcseaman.com"
}

variable "hosted_zone_id" {
  type        = string
  description = "Hosted zone id"
  default     = "Z1NTL75ESDHPUU"
}

variable "api_url" {
  type        = string
  description = "API Url for custom domain and DNS record set"
  default     = "api.live.andrewcseaman.com"
}

variable "enabled_apis" {
  type        = set(string)
  description = "APIs to deploy (null = all, see modules/backend/variables.tf). Data in DynamoDB/S3 is kept when an API is removed."
  default = [
    "budget",
    "chess",
    "compare_acnh",
    "event",
    "linker",
    "mame_highscore",
    "splitomatic",
  ]
}
