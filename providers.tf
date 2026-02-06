provider "qovery" {
  # token is set via QOVERY_API_TOKEN environment variable
}

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = var.common_tags
  }
}
