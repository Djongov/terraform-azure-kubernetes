variable "subscription_id" {}
variable "environment" {}
variable "location" {}
variable "k8s_cluster" { default = null }
variable "resource_group_name" { default = null }
variable "acr_id" { default = null }

# terraform {
#   backend "azurerm" {
#     resource_group_name  = "<storage-account-resource-group>"
#     storage_account_name = "<your-storage-account-name>"
#     subscription_id      = "<storage-account-subscription-id>"
#     container_name       = "tfstate"
#     key                  = "whatever-this-module-is.tfstate"
#     use_azuread_auth     = true # Use Azure AD to authenticate, so if you are logged in with az cli, az account list, az login
#   }
# }

locals {
  common_tags = {
    common_tag = "common_tag_value"
  }
  project_name = "aks-test"
  repo_name    = "terraform-azure-kubernetes"
}

module "whatever-this-module-is" {
  #source               = "git@github.com:Djongov/terraform-azure-kubernetes.git?ref=main"
  source              = "../"
  project_name        = local.project_name
  environment         = var.environment
  location            = var.location
  subscription_id     = var.subscription_id
  common_tags         = local.common_tags
  repo_name           = local.repo_name
  k8s_cluster         = var.k8s_cluster
  resource_group_name = var.resource_group_name
  acr_id              = var.acr_id
}

output "apps_summary" {
  value = module.whatever-this-module-is.apps_summary
}