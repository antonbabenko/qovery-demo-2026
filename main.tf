terraform {
  required_version = ">= 1.0"

  required_providers {
    qovery = {
      source  = "qovery/qovery"
      version = ">= 0.40"
    }
    aws = {
      source  = "hashicorp/aws"
      version = ">= 6.0"
    }
  }
}

# Qovery organization and project data sources
data "qovery_organization" "this" {
  id = var.qovery_organization_id
}

data "qovery_project" "this" {
  id = var.qovery_project_id
}

# Qovery cluster reference
data "qovery_cluster" "this" {
  organization_id = var.qovery_organization_id
  id              = var.qovery_cluster_id
}

# S3 bucket for application storage
resource "aws_s3_bucket" "app_storage" {
  for_each = var.s3_buckets

  region = var.aws_region

  bucket        = each.value.name
  force_destroy = true

  tags = merge(
    var.common_tags,
    each.value.tags,
    {
      ManagedBy   = "Terraform"
      QoveryEnv   = each.value.environment
      Application = each.value.application
    }
  )
}

resource "aws_s3_bucket_versioning" "app_storage" {
  for_each = { for k, v in var.s3_buckets : k => v if v.versioning_enabled }

  bucket = aws_s3_bucket.app_storage[each.key].id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_lifecycle_configuration" "app_storage" {
  for_each = { for k, v in var.s3_buckets : k => v if v.lifecycle_rules != null }

  bucket = aws_s3_bucket.app_storage[each.key].id

  dynamic "rule" {
    for_each = each.value.lifecycle_rules
    content {
      id     = rule.value.id
      status = rule.value.enabled ? "Enabled" : "Disabled"

      dynamic "expiration" {
        for_each = rule.value.expiration_days != null ? [1] : []
        content {
          days = rule.value.expiration_days
        }
      }

      dynamic "transition" {
        for_each = rule.value.transitions != null ? rule.value.transitions : []
        content {
          days          = transition.value.days
          storage_class = transition.value.storage_class
        }
      }
    }
  }
}

# Qovery environment
resource "qovery_environment" "this" {
  for_each = var.environments

  name       = each.value.name
  project_id = data.qovery_project.this.id
  cluster_id = data.qovery_cluster.this.id
  mode       = each.value.mode
}

# Qovery application with S3 environment variables
resource "qovery_application" "this" {
  for_each = var.applications

  name                  = each.value.name
  environment_id        = qovery_environment.this[each.value.environment_key].id
  cpu                   = each.value.cpu
  memory                = each.value.memory
  min_running_instances = each.value.min_instances
  max_running_instances = each.value.max_instances

  # Git repository configuration (attribute, not block)
  git_repository = {
    url       = each.value.git_repository.url
    branch    = each.value.git_repository.branch
    root_path = try(each.value.git_repository.root_path, "/")
  }

  build_mode      = try(each.value.build_mode, "DOCKER")
  dockerfile_path = try(each.value.build_mode, "DOCKER") == "DOCKER" ? try(each.value.dockerfile_path, "Dockerfile") : null

  # Ports configuration (list attribute)
  ports = [
    {
      internal_port       = each.value.port
      external_port       = try(each.value.external_port, each.value.port)
      publicly_accessible = each.value.publicly_accessible
      protocol            = "HTTP"
      is_default          = true
    }
  ]

  # Healthchecks configuration (required)
  healthchecks = {
    readiness_probe = {
      type = {
        http = {
          port   = each.value.port
          scheme = "HTTP"
          path   = "/"
        }
      }
      initial_delay_seconds = 30
      period_seconds        = 10
      timeout_seconds       = 10
      success_threshold     = 1
      failure_threshold     = 3
    }
    liveness_probe = {
      type = {
        http = {
          port   = each.value.port
          scheme = "HTTP"
          path   = "/"
        }
      }
      initial_delay_seconds = 30
      period_seconds        = 10
      timeout_seconds       = 10
      success_threshold     = 1
      failure_threshold     = 3
    }
  }

  # Merge S3 environment variables with custom environment variables
  environment_variables = concat(
    # S3 bucket environment variables (if bucket is linked)
    each.value.s3_bucket_key != null ? [
      {
        key   = "S3_BUCKET_NAME"
        value = aws_s3_bucket.app_storage[each.value.s3_bucket_key].id
      },
      {
        key   = "S3_BUCKET_REGION"
        value = aws_s3_bucket.app_storage[each.value.s3_bucket_key].region
      },
      {
        key   = "S3_BUCKET_ARN"
        value = aws_s3_bucket.app_storage[each.value.s3_bucket_key].arn
      }
    ] : [],
    # Custom environment variables
    [
      for k, v in try(each.value.environment_variables, {}) : {
        key   = k
        value = v
      }
    ]
  )
}
