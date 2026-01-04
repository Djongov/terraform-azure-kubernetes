resource "azurerm_kubernetes_cluster_node_pool" "this" {
  for_each = local.namespace_node_pools

  name                  = substr(replace(each.key, "-", ""), 0, 12) # 12 letters max, remove hyphens
  kubernetes_cluster_id = azurerm_kubernetes_cluster.this[0].id
  vm_size               = each.value.vm_size
  node_count            = each.value.node_count
  min_count             = each.value.auto_scaling_enabled != null && each.value.min_count != null ? each.value.min_count : null
  max_count             = each.value.auto_scaling_enabled != null && each.value.max_count != null ? each.value.max_count : null
  auto_scaling_enabled  = each.value.auto_scaling_enabled != null ? each.value.auto_scaling_enabled : false
  vnet_subnet_id        = var.vnet_subnet_id != null ? var.vnet_subnet_id : azurerm_subnet.this[0].id

  temporary_name_for_rotation = substr("${replace(each.key, "-", "")}tmp", 0, 12)

  upgrade_settings {
    drain_timeout_in_minutes      = 0
    max_surge                     = "10%"
    node_soak_duration_in_minutes = 0
  }

  # Taint the node pool so only pods from this namespace can run here
  # This ensures workload isolation per namespace
  node_taints = [
    "namespace=${each.key}:NoSchedule"
  ]
}
