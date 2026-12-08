terraform {
  # variable validations referencing other variables require >= 1.9
  required_version = ">= 1.9"

  required_providers {
    random = {
      source = "hashicorp/random"
    }

    cloudinit = {
      source = "hashicorp/cloudinit"
    }

    google = {
      source = "hashicorp/google"
    }
  }
}

provider "google" {
  # authentication configured via env!
  project = var.project_id
  region  = var.region
}
