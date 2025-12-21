resource "kubernetes_manifest" "app_ingress" {
  for_each = local.flat_apps_ingress

  manifest = {
    apiVersion = "networking.k8s.io/v1"
    kind       = "Ingress"
    metadata = merge(
      {
        name      = "${each.key}-ingress"
        namespace = each.value.namespace
      },
      length(each.value.annotations) > 0 ? {
        annotations = each.value.annotations
      } : {}
    )
    spec = merge(
      {
        ingressClassName = "webapprouting.kubernetes.azure.com"
        rules = [{
          host = each.value.host
          http = {
            paths = [{
              path     = each.value.path
              pathType = "Prefix"
              backend = {
                service = {
                  name = each.value.service_name
                  port = {
                    number = tonumber(each.value.service_port)
                  }
                }
              }
            }]
          }
        }]
      },
      each.value.tls_secret != null ? {
        tls = [{
          hosts      = [each.value.host]
          secretName = each.value.tls_secret
        }]
      } : {}
    )
  }

}

# resource "helm_release" "nginx_ingress" {
#   count = var.k8s_cluster.ingress == "nginx" ? 1 : 0

#   name       = "nginx-ingress"
#   repository = "https://kubernetes.github.io/ingress-nginx"
#   chart      = "ingress-nginx"
#   version    = "4.7.0"

#   namespace        = "ingress-nginx"
#   create_namespace = true

#   values = [
#     yamlencode({
#       controller = {
#         publishService = {
#           enabled = true
#         }
#         service = {
#           type = "LoadBalancer"
#         }
#         config = {
#           "proxy-buffer-size"       = "16k"
#           "proxy-buffers-number"    = "8"
#           "proxy-busy-buffers-size" = "16k"
#         }
#       }
#     })
#   ]
# }
