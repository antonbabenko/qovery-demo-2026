variable "qovery_organization_id" {
  description = "Qovery organization ID"
  type        = string
}

variable "qovery_project_id" {
  description = "Qovery project ID (get from Qovery console)"
  type        = string
}

variable "qovery_cluster_id" {
  description = "Qovery cluster ID where environments will be deployed"
  type        = string
}

variable "aws_region" {
  description = "AWS region for resources"
  type        = string
  default     = "eu-west-1"
}

variable "common_tags" {
  description = "Common tags to apply to all AWS resources"
  type        = map(string)
  default     = {}
}

variable "s3_buckets" {
  description = "Map of S3 buckets to create for applications"
  type = map(object({
    name               = string
    environment        = string
    application        = string
    versioning_enabled = optional(bool, false)
    tags               = optional(map(string), {})
    lifecycle_rules = optional(list(object({
      id              = string
      enabled         = bool
      expiration_days = optional(number)
      transitions = optional(list(object({
        days          = number
        storage_class = string
      })))
    })))
  }))
  default = {}
}

variable "environments" {
  description = "Map of Qovery environments to create"
  type = map(object({
    name = string
    mode = string # "DEVELOPMENT" or "PRODUCTION"
  }))
  default = {}
}

variable "applications" {
  description = "Map of Qovery applications to deploy"
  type = map(object({
    name                = string
    environment_key     = string # Reference to environments map key
    cpu                 = number # CPU in millicores
    memory              = number # Memory in MB
    min_instances       = optional(number, 1)
    max_instances       = optional(number, 1)
    port                = number
    external_port       = optional(number) # External port (defaults to port if not set)
    publicly_accessible = optional(bool, true)
    git_repository = object({
      url       = string
      branch    = string
      root_path = optional(string, "/")
    })
    build_mode            = optional(string, "DOCKER")
    dockerfile_path       = optional(string, "Dockerfile")
    s3_bucket_key         = optional(string) # Reference to s3_buckets map key
    environment_variables = optional(map(string), {})
  }))
  default = {}
}
