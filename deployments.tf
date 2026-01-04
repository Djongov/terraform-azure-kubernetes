
resource "kubernetes_deployment_v1" "apps" {
  for_each = {
    for app in local.apps_flat : "${app.namespace}-${app.app_name}" => app
  }

  depends_on = [kubernetes_namespace_v1.apps]

  metadata {
    name      = each.value.app_name
    namespace = each.value.namespace
    labels = {
      app = each.value.app_name
    }
  }

  spec {
    replicas = lookup(each.value.deployment, "replicas", 1)

    selector {
      match_labels = {
        app = each.value.app_name
      }
    }

    template {
      metadata {
        labels = {
          app = each.value.app_name
        }
      }

      spec {
        # Add a toleration to allow this pod to be scheduled on the namespace's dedicated node pool
        # Only add this if the namespace has a dedicated node pool defined
        dynamic "toleration" {
          for_each = contains(keys(local.namespace_node_pools), each.value.namespace) ? [1] : []
          content {
            key      = "namespace"
            operator = "Equal"
            value    = each.value.namespace
            effect   = "NoSchedule"
          }
        }
        # --------------------
        dynamic "volume" {
          for_each = each.value.tls != null ? [each.value.tls] : []
          content {
            name = "tls-secret"

            csi {
              driver    = "secrets-store.csi.k8s.io"
              read_only = true
              volume_attributes = {
                secretProviderClass = "${each.value.namespace}-${each.value.app_name}-spc"
              }
            }
          }
        }

        dynamic "volume" {
          for_each = each.value.secrets != null ? [each.value.secrets] : []
          content {
            name = "app-secrets"

            csi {
              driver    = "secrets-store.csi.k8s.io"
              read_only = true
              volume_attributes = {
                secretProviderClass = "${each.value.namespace}-${each.value.app_name}-secrets-spc"
              }
            }
          }
        }

        container {
          name  = each.value.app_name
          image = each.value.repository

          port {
            container_port = each.value.deployment.container_port
          }

          dynamic "resources" {
            for_each = lookup(each.value.deployment, "resources", null) != null ? [each.value.deployment.resources] : []
            content {
              requests = lookup(resources.value, "requests", null)
              limits   = lookup(resources.value, "limits", null)
            }
          }

          dynamic "env" {
            for_each = coalesce(each.value.deployment.env, {})

            content {
              name  = env.key
              value = env.value
            }
          }

          # Inject secrets from Key Vault as env vars
          dynamic "env" {
            for_each = each.value.secrets != null ? each.value.secrets.key_vault_secrets : []
            content {
              name = env.value.env_var_name
              value_from {
                secret_key_ref {
                  name = each.value.secrets.secret_name
                  key  = env.value.env_var_name
                }
              }
            }
          }

          dynamic "volume_mount" {
            for_each = each.value.tls != null ? [each.value.tls] : []
            content {
              name       = "tls-secret"
              mount_path = "/mnt/secrets/tls"
              read_only  = true
            }
          }

          dynamic "volume_mount" {
            for_each = each.value.secrets != null ? [each.value.secrets] : []
            content {
              name       = "app-secrets"
              mount_path = "/mnt/secrets/app"
              read_only  = true
            }
          }
        }
      }
    }
  }
}

