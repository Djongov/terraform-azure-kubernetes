# Location for the resources, it will be used in naming and tagging of resources
variable "resource_group_name" {
  description = "Name for the resource group"
  type        = string
  default     = null
}
variable "location" {
  description = "Location for the resources"
  type        = string
  default     = "westeurope"
}

# Plays a role in naming and tagging of resources
variable "environment" {
  description = "Environment for the application"
  type        = string
}

# Subscription id for where to deploy the resources
variable "subscription_id" {
  description = "Subscription id"
  type        = string
}

variable "project_name" {
  description = "Project name for the resources"
  type        = string
}

variable "repo_name" {
  description = "name of the repository"
  type        = string
  default     = null
}

# Common tags that will be applied to all resources
variable "common_tags" {
  type    = map(string)
  default = {}
}

variable "vnet_subnet_id" {
  description = "Vnet subnet id for the resources"
  type        = string
  default     = null
}

variable "acr_id" {
  description = "Azure Container Registry ID for the resources"
  type        = string
  default     = null
}

# K8s clusters
variable "k8s_cluster" {
  description = "AKS configuration including app deployments"
  type = object({
    network_plugin                   = string           # "azure, kubenet, or none"
    network_policy                   = string           # "calico, azure, or none"
    default_node_pool_node_count     = optional(number) # default is 1
    default_node_pool_vm_size        = optional(string) # default is "Standard_B4ms"
    system_node_pool_for_apps_only   = optional(bool)   # default is false, if true only system components can run on system pool
    key_vault_id                     = string
    ingress                          = string         # "nginx" or "agic" or "addon"
    oidc_issuer_enabled              = optional(bool) # default is false
    workload_identity_enabled        = optional(bool) # default is false
    tags                             = optional(map(string))
    namespaces = optional(map(object({
      node_pool = optional(object({
        node_count           = number
        vm_size              = string
        min_count            = optional(number)
        max_count            = optional(number)
        auto_scaling_enabled = optional(bool)
      }))
      apps = map(object({
        repository = string
        tls = optional(object({
          certificate_name = optional(string)
          secret_name      = optional(string)
        }))
        secrets = optional(object({
          secret_name = string
          key_vault_secrets = list(object({
            key_vault_secret_name = string
            env_var_name          = string
          }))
        }))
        deployment = object({
          container_port = number
          env            = optional(map(string))
          replicas       = optional(number)
          autoscaling = optional(object({
            enabled                           = bool
            min_replicas                      = number
            max_replicas                      = number
            target_cpu_utilization_percent    = optional(number)
            target_memory_utilization_percent = optional(number)
          }))
          resources = optional(object({
            requests = optional(object({
              cpu    = optional(string)
              memory = optional(string)
            }))
            limits = optional(object({
              cpu    = optional(string)
              memory = optional(string)
            }))
          }))
        })
        service = object({
          type = string
          port = number
        })
        ingress = optional(object({
          host        = string
          path        = string
          annotations = optional(map(string))
        }))
      }))
    })))
  })
}
