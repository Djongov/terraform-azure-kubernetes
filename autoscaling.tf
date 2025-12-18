resource "kubernetes_horizontal_pod_autoscaler_v2" "apps" {
  for_each = {
    for app in local.apps_flat : "${app.namespace}-${app.app_name}" => app
    if try(app.deployment.autoscaling.enabled, false) == true
  }

  depends_on = [kubernetes_deployment_v1.apps]

  metadata {
    name      = each.value.app_name
    namespace = each.value.namespace
  }

  spec {
    scale_target_ref {
      api_version = "apps/v1"
      kind        = "Deployment"
      name        = each.value.app_name
    }

    min_replicas = each.value.deployment.autoscaling.min_replicas
    max_replicas = each.value.deployment.autoscaling.max_replicas

    dynamic "metric" {
      for_each = each.value.deployment.autoscaling.target_cpu_utilization_percent != null ? [1] : []
      content {
        type = "Resource"
        resource {
          name = "cpu"
          target {
            type                = "Utilization"
            average_utilization = each.value.deployment.autoscaling.target_cpu_utilization_percent
          }
        }
      }
    }

    dynamic "metric" {
      for_each = each.value.deployment.autoscaling.target_memory_utilization_percent != null ? [1] : []
      content {
        type = "Resource"
        resource {
          name = "memory"
          target {
            type                = "Utilization"
            average_utilization = each.value.deployment.autoscaling.target_memory_utilization_percent
          }
        }
      }
    }
  }
}
