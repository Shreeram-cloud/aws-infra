variable "project_name" { type = string }
variable "environment" { type = string }
variable "enable_versioning" { type = bool }
variable "lifecycle_glacier_days" { type = number }
variable "lifecycle_expiry_days" { type = number }

terraform {
  required_providers {
    random = {
      source  = "hashicorp/random"
      version = "~> 3.0"
    }
  }
}
