
terraform {
  required_version = ">= 1.8.0"

  required_providers {
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "~> 3.5.0"
    }

    helm = {
      source  = "hashicorp/helm"
      version = "~> 3.3.0"
    }
  }

  backend "consul" {
    address = "127.0.0.1:8500"
    scheme  = "http"
    path    = "terraform/ai-helpdesk-consul-lab"
    lock    = true
  }
}

# Kubernetes Provider
provider "kubernetes" {
  config_path    = pathexpand("~/.kube/config")
  config_context = "helpdesk-local"
}
# Helm Provider
provider "helm" {
  kubernetes = {
    config_path    = pathexpand("~/.kube/config")
    config_context = "helpdesk-local"
  }
}
# Terraform-managed practice namespace
resource "kubernetes_namespace_v1" "remote_lab" {
  metadata {
    name = "terraform-remote-lab"

    labels = {
      managed-by = "terraform"
      purpose    = "remote-state-learning"
    }
  }
}

# Existing AI Helpdesk Helm release
resource "helm_release" "ai_helpdesk" {
  name      = "helpdesk-helm"
  namespace = "helpdesk"

  chart = abspath("${path.module}/../charts/ai-helpdesk")

  values = [
    file("${path.module}/helpdesk-values.yaml")
  ]

  wait    = true
  timeout = 300
}

# Output
output "namespace_name" {
  description = "Namespace managed using the Consul backend"
  value       = kubernetes_namespace_v1.remote_lab.metadata[0].name
}