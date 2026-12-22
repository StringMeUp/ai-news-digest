terraform {
  required_version = ">= 1.6"

  required_providers {
    render = {
      source  = "render-oss/render"
      version = "~> 1.9"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
  }
}

# Reads RENDER_API_KEY and RENDER_OWNER_ID from the shell.
provider "render" {}

variable "repo_url" {
  description = "Your GitHub repository, for example https://github.com/YOUR-NAME/ai-news"
  type        = string
}

variable "name_prefix" {
  description = "Start of every Render name. It becomes part of the public URLs, so make it unique."
  type        = string
}

variable "region" {
  type    = string
  default = "frankfurt"
}

variable "frontend_url" {
  description = "Set this only if the app_url output differs from https://<name_prefix>-app.onrender.com"
  type        = string
  default     = null
}

locals {
  frontend_url = coalesce(var.frontend_url, "https://${var.name_prefix}-app.onrender.com")
}

resource "random_password" "ingest_api_key" {
  length  = 40
  special = false
}

resource "random_password" "app_password" {
  length  = 16
  special = false
}

# Free plan: one per workspace, deleted some time after it expires at 30 days.
resource "render_postgres" "db" {
  name          = "${var.name_prefix}-db"
  plan          = "free"
  region        = var.region
  version       = "17"
  database_name = "news"
  database_user = "news"
}

resource "render_web_service" "api" {
  name              = "${var.name_prefix}-api"
  plan              = "free"
  region            = var.region
  root_directory    = "backend"
  health_check_path = "/api/health"
  start_command     = "alembic upgrade head && uvicorn app.main:app --host 0.0.0.0 --port $PORT"

  runtime_source = {
    native_runtime = {
      repo_url            = var.repo_url
      branch              = "main"
      auto_deploy_trigger = "checksPass"
      runtime             = "python"
      build_command       = "pip install -r requirements.txt"
    }
  }

  env_vars = {
    PYTHON_VERSION = { value = "3.13.5" }
    DATABASE_URL   = { value = render_postgres.db.connection_info.internal_connection_string }
    INGEST_API_KEY = { value = random_password.ingest_api_key.result }
    APP_PASSWORD   = { value = random_password.app_password.result }
    CORS_ORIGINS   = { value = local.frontend_url }
  }
}

resource "render_static_site" "app" {
  name                = "${var.name_prefix}-app"
  repo_url            = var.repo_url
  branch              = "main"
  auto_deploy_trigger = "checksPass"
  root_directory      = "frontend"
  build_command       = "npm ci && npm run build"
  publish_path        = "dist"

  env_vars = {
    NODE_VERSION = { value = "24" }
    VITE_API_URL = { value = render_web_service.api.url }
  }

  # Every path serves index.html, so reloading /sources works.
  routes = [{ type = "rewrite", source = "/*", destination = "/index.html" }]
}

output "app_url" {
  value = render_static_site.app.url
}

output "api_url" {
  value = render_web_service.api.url
}

output "ingest_api_key" {
  value     = random_password.ingest_api_key.result
  sensitive = true
}

output "app_password" {
  value     = random_password.app_password.result
  sensitive = true
}
