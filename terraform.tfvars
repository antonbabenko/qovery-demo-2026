common_tags = {
  Demo = "livestream-2026"
}

# S3 Buckets - MUST USE GLOBALLY UNIQUE NAMES
s3_buckets = {
  api_uploads = {
    name               = "qovery-demo-api-uploads-1"
    environment        = "production"
    application        = "backend"
    versioning_enabled = true
  }
}

# Qovery Environments - 3 environments for clone demo
environments = {
  production = {
    name = "production"
    mode = "PRODUCTION"
  }

  staging = {
    name = "staging"
    mode = "DEVELOPMENT"
  }

  dev = {
    name = "development"
    mode = "DEVELOPMENT"
  }

  test = {
    name = "test"
    mode = "DEVELOPMENT"
  }

}

# Qovery Applications - Public demo app
applications = {
  backend = {
    name                = "backend"
    environment_key     = "production"
    cpu                 = 250 # 0.25 vCPU
    memory              = 128 # 128 MB
    min_instances       = 1
    max_instances       = 1
    port                = 5555
    external_port       = 443
    publicly_accessible = true

    git_repository = {
      url       = "https://github.com/antonbabenko/ShortMe-URL-Shortener.git"
      branch    = "main"
      root_path = "/"
    }

    build_mode      = "DOCKER"
    dockerfile_path = "Dockerfile"
    s3_bucket_key   = "api_uploads"

    environment_variables = {
      PORT  = "5555"
      DEBUG = "false"
    }
  }

  backend_test = {
    name                = "backend"
    environment_key     = "test"
    cpu                 = 250 # 0.25 vCPU
    memory              = 128 # 128 MB
    min_instances       = 1
    max_instances       = 1
    port                = 5555
    external_port       = 443
    publicly_accessible = true

    git_repository = {
      url       = "https://github.com/antonbabenko/ShortMe-URL-Shortener.git"
      branch    = "main"
      root_path = "/"
    }

    build_mode      = "DOCKER"
    dockerfile_path = "Dockerfile"
    s3_bucket_key   = "api_uploads"

    environment_variables = {
      PORT  = "5555"
      DEBUG = "false"
    }
  }
}
