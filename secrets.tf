resource "kubernetes_manifest" "tls_secret_provider_class" {
  for_each = local.flat_apps_tls

  manifest = {
    apiVersion = "secrets-store.csi.x-k8s.io/v1"
    kind       = "SecretProviderClass"
    metadata = {
      name      = "${each.value.namespace}-${each.value.app_name}-spc"
      namespace = each.value.namespace
    }
    spec = {
      provider = "azure"
      secretObjects = [{
        secretName = each.value.secret_name != null ? each.value.secret_name : "ingress-tls"
        type       = "kubernetes.io/tls"
        data = [
          {
            objectName = each.value.certificate_name
            key        = "tls.key"
          },
          {
            objectName = each.value.certificate_name
            key        = "tls.crt"
          }
        ]
      }]
      parameters = {
        usePodIdentity         = "false"
        useVMManagedIdentity   = "true"
        userAssignedIdentityID = azurerm_kubernetes_cluster.this[0].key_vault_secrets_provider[0].secret_identity[0].client_id
        keyvaultName           = data.azurerm_key_vault.default[0].name
        tenantId               = data.azurerm_client_config.current.tenant_id
        objects                = "array:\n  - |\n    objectName: ${each.value.certificate_name}\n    objectType: secret\n"
      }
    }
  }

  depends_on = [azurerm_kubernetes_cluster.this]
}

# SecretProviderClass for app secrets from Key Vault
resource "kubernetes_manifest" "app_secrets_provider_class" {
  for_each = local.flat_apps_secrets

  manifest = {
    apiVersion = "secrets-store.csi.x-k8s.io/v1"
    kind       = "SecretProviderClass"
    metadata = {
      name      = "${each.value.namespace}-${each.value.app_name}-secrets-spc"
      namespace = each.value.namespace
    }
    spec = {
      provider = "azure"
      secretObjects = [{
        secretName = each.value.secret_name
        type       = "Opaque"
        data = [
          for kv_secret in each.value.key_vault_secrets : {
            objectName = kv_secret.key_vault_secret_name
            key        = kv_secret.env_var_name
          }
        ]
      }]
      parameters = {
        usePodIdentity         = "false"
        useVMManagedIdentity   = "true"
        userAssignedIdentityID = azurerm_kubernetes_cluster.this[0].key_vault_secrets_provider[0].secret_identity[0].client_id
        keyvaultName           = data.azurerm_key_vault.default[0].name
        tenantId               = data.azurerm_client_config.current.tenant_id
        objects = join("", [
          "array:\n",
          join("", [
            for kv_secret in each.value.key_vault_secrets :
            "  - |\n    objectName: ${kv_secret.key_vault_secret_name}\n    objectType: secret\n"
          ])
        ])
      }
    }
  }

  depends_on = [kubernetes_namespace_v1.apps]
}
