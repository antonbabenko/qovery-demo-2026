output "s3_buckets" {
  description = "Map of created S3 buckets"
  value = {
    for k, bucket in aws_s3_bucket.app_storage : k => {
      id     = bucket.id
      arn    = bucket.arn
      region = bucket.region
    }
  }
}

output "environments" {
  description = "Map of created Qovery environments"
  value = {
    for k, env in qovery_environment.this : k => {
      id   = env.id
      name = env.name
      mode = env.mode
    }
  }
}

output "applications" {
  description = "Map of deployed Qovery applications with domain information"
  value = {
    for k, app in qovery_application.this : k => {
      id               = app.id
      name             = app.name
      environment      = app.environment_id
      external_host    = try(app.external_host, "Pending deployment")
      internal_host    = try(app.internal_host, "Pending deployment")
      linked_s3_bucket = try(var.applications[k].s3_bucket_key, "None")
      cpu              = app.cpu
      memory           = app.memory
    }
  }
}

# NEW: Quick reference for application URLs (Phase 3 demo)
output "application_urls" {
  description = "Quick reference for application URLs"
  value = {
    for k, app in qovery_application.this : k =>
    try("https://${app.external_host}", "URL will be available after deployment")
  }
}

# NEW: Show S3 to Application connectivity (Phase 3 demo)
output "s3_application_links" {
  description = "Mapping of S3 buckets to applications (demonstrates connectivity)"
  value = {
    for k, app in var.applications : k => {
      application = app.name
      environment = app.environment_key
      s3_bucket   = try(var.s3_buckets[app.s3_bucket_key].name, "None")
      injected_vars = app.s3_bucket_key != null ? [
        "S3_BUCKET_NAME",
        "S3_BUCKET_REGION",
        "S3_BUCKET_ARN"
      ] : []
    }
  }
}
