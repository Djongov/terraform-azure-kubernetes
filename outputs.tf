output "kube_config" {
  value = length(var.k8s_cluster) > 0 ? azurerm_kubernetes_cluster.this[0].kube_config : null
  #sensitive = true
}

output "debug_kube_config" {
  value = azurerm_kubernetes_cluster.this[0].kube_config
}

output "name" {
  value = azurerm_kubernetes_cluster.this[0].name
}
output "id" {
  value = azurerm_kubernetes_cluster.this[0].id
}

output "apps_summary" {
  description = "Summary of deployed applications with their configuration and access details"
  value = {
    for key, app in local.flat_apps_ingress : key => {
      app_name       = app.app_name
      namespace      = app.namespace
      node_pool      = contains(keys(local.namespace_node_pools), app.namespace) ? "dedicated" : "system"
      vm_size        = contains(keys(local.namespace_node_pools), app.namespace) ? local.namespace_node_pools[app.namespace].vm_size : var.k8s_cluster.default_node_pool_vm_size
      node_count     = contains(keys(local.namespace_node_pools), app.namespace) ? local.namespace_node_pools[app.namespace].node_count : var.k8s_cluster.default_node_pool_node_count
      container_port = local.apps_flat[index([for a in local.apps_flat : "${a.namespace}-${a.app_name}"], key)].deployment.container_port
      service_port   = app.service_port
      hostname       = app.host
      public_ip      = try(data.kubernetes_service_v1.ingress_controller[0].status[0].load_balancer[0].ingress[0].ip, "pending")
      url            = "https://${app.host}"
    }
  }
}
