subscription_id     = "xxxxxxx"
environment         = "dev"
location            = "westeurope"
resource_group_name = "aks-tests"

acr_id = "/subscriptions/xxxxxxx/resourceGroups/ACR_POC/providers/Microsoft.ContainerRegistry/registries/ACR"

k8s_cluster = {
  key_vault_id   = "/subscriptions/xxxxxxx/resourceGroups/aks-tests/providers/Microsoft.KeyVault/vaults/aks-tests-kv"
  network_plugin = "azure"
  network_policy = "azure"
  ingress        = "nginx"
  namespaces = {
    azure-waf-manager = {
      node_pool = {
        node_count = 1
        vm_size    = "Standard_B4ms"
      }
      apps = {
        azure-waf-manager = {
          repository = "ACR.azurecr.io/azure-waf-manager:v0.5.2"
          deployment = {
            container_port = 80
            replicas       = 2
            autoscaling = {
              enabled                        = true
              min_replicas                   = 2
              max_replicas                   = 4
              target_cpu_utilization_percent = 70
            }
            resources = {
              requests = {
                cpu    = "100m"
                memory = "128Mi"
              }
              limits = {
                cpu    = "500m"
                memory = "512Mi"
              }
            }
            env = {
              ACCESS_LOGS            = "/var/log/apache2"
              DB_NAME                = "azure_waf_manager"
              DB_PORT                = "3306"
              DB_SSL                 = "true"
              DB_DRIVER              = "mysql"
              DOCKER_ENABLE_CI       = "true"
              GOOGLE_LOGIN_ENABLED   = "false"
              LOCAL_LOGIN_ENABLED    = "false"
              MSLIVE_LOGIN_ENABLED   = "false"
              ENTRA_ID_LOGIN_ENABLED = "true"
              SENDGRID_ENABLED       = "false"
            }
          }
          secrets = {
            secret_name = "app-secrets"
            key_vault_secrets = [
              {
                key_vault_secret_name = "azure-waf-manager-client-id"
                env_var_name          = "AZURE_SERVICE_PRINCIPAL_CLIENT_ID"
              },
              {
                key_vault_secret_name = "azure-waf-manager-client-secret"
                env_var_name          = "AZURE_SERVICE_PRINCIPAL_CLIENT_SECRET"
              },
              {
                key_vault_secret_name = "azure-waf-manager-tenant-id"
                env_var_name          = "AZURE_SERVICE_PRINCIPAL_TENANT_ID"
              },
              {
                key_vault_secret_name = "azure-waf-manager-client-id"
                env_var_name          = "ENTRA_ID_CLIENT_ID"
              },
              {
                key_vault_secret_name = "azure-waf-manager-client-secret"
                env_var_name          = "ENTRA_ID_CLIENT_SECRET"
              },
              {
                key_vault_secret_name = "azure-waf-manager-tenant-id"
                env_var_name          = "ENTRA_ID_TENANT_ID"
              },
              {
                key_vault_secret_name = "azure-waf-manager-workspace-id"
                env_var_name          = "AZURE_WORKSPACE_ID"
              },
              {
                key_vault_secret_name = "azure-waf-manager-awm-prd-we-hostname"
                env_var_name          = "DB_HOST"
              },
              {
                key_vault_secret_name = "azure-waf-manager-awm-prd-we-username"
                env_var_name          = "DB_USER"
              },
              {
                key_vault_secret_name = "azure-waf-manager-awm-prd-we-password"
                env_var_name          = "DB_PASS"
              },
              {
                key_vault_secret_name = "azure-waf-manager-jwt-private-key"
                env_var_name          = "JWT_PRIVATE_KEY"
              },
              {
                key_vault_secret_name = "azure-waf-manager-jwt-public-key"
                env_var_name          = "JWT_PUBLIC_KEY"
              },
              {
                key_vault_secret_name = "azure-waf-manager-ssh-password"
                env_var_name          = "SSH_PASSWORD"
              },
              {
                key_vault_secret_name = "azure-waf-manager-sunwell-api-key"
                env_var_name          = "SUNWELL_API_KEY"
              }
            ]
          }
          service = {
            type = "ClusterIP"
            port = 80
          }
          ingress = {
            host = "azure-waf-manager.example.com"
            path = "/"
          }
          tls = {
            certificate_name = "example-com-wildcard"
            secret_name      = "ingress-tls"
          }
        }
      }
    }
    quickchart = {
      node_pool = {
        node_count = 1
        vm_size    = "Standard_B4ms"
      }
      apps = {
        quickchart = {
          repository = "ianw/quickchart:v1.8.1"
          deployment = {
            container_port = 3400
            replicas       = 2
            resources = {
              requests = {
                cpu    = "100m"
                memory = "128Mi"
              }
              limits = {
                cpu    = "500m"
                memory = "512Mi"
              }
            }
          }
          service = {
            type = "ClusterIP"
            port = 80
          }
          ingress = {
            host = "quickchart.example.com"
            path = "/"
          }
          tls = {
            certificate_name = "example-com-wildcard"
            secret_name      = "ingress-tls"
          }
        }
        nginxdemo = {
          repository = "nginxdemos/hello:plain-text"
          deployment = {
            container_port = 80
          }
          service = {
            type = "ClusterIP"
            port = 80
          }
          ingress = {
            host = "nginxdemo.example.com"
            path = "/"
          }
          tls = {
            certificate_name = "example-com-wildcard"
            secret_name      = "ingress-tls"
          }
        }
      }
    }
  }
}