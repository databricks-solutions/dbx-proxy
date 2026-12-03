terraform {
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
