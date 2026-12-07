terraform {
  required_version = ">= 1.8.0"

  required_providers {
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "~> 3.5.0"
    }
  }
}

provider "kubernetes" {
  config_path    = pathexpand("~/.kube/config")
  config_context = "helpdesk-local"
}

resource "kubernetes_namespace_v1" "lab" {
  metadata {
    name = "terraform-lab"

    labels = {
      managed-by = "terraform"
      purpose    = "learning"
    }
  }
}

output "namespace_name" {
  description = "Name of the namespace managed by Terraform"
  value       = kubernetes_namespace_v1.lab.metadata[0].name
}
