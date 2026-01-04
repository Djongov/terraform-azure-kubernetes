locals {
  # let's define common tags that we can use to apply to all resources
  common_tags = merge({
    "managed-by"  = "terraform"
    "environment" = var.environment
    #"last-updated-by"  = data.azuread_user.current_user.user_principal_name
    #"last_updated_at" = plantimestamp() # it is a cool idea but can be a lot of output so for now it's off
    },
    var.common_tags != null ? var.common_tags : {},
    var.repo_name != null ? { "repo-name" = var.repo_name } : {}
  )

  location_abbreviations = {
    # Europe
    "West Europe"          = "we"
    "westeurope"           = "we"
    "North Europe"         = "ne"
    "northeurope"          = "ne"
    "France Central"       = "fc"
    "francecentral"        = "fc"
    "France South"         = "fs"
    "francesouth"          = "fs"
    "Germany West Central" = "gwc"
    "germanywestcentral"   = "gwc"
    "Germany North"        = "gn"
    "germanynorth"         = "gn"
    "Norway East"          = "noe"
    "norwayeast"           = "noe"
    "Norway West"          = "now"
    "norwaywest"           = "now"
    "Sweden Central"       = "sec"
    "swedencentral"        = "sec"
    "Sweden South"         = "ses"
    "swedensouth"          = "ses"
    "Switzerland North"    = "swn"
    "switzerlandnorth"     = "swn"
    "Switzerland West"     = "sww"
    "switzerlandwest"      = "sww"
    "UK South"             = "uks"
    "uksouth"              = "uks"
    "UK West"              = "ukw"
    "ukwest"               = "ukw"

    # Americas
    "East US"          = "eus"
    "eastus"           = "eus"
    "East US 2"        = "eus2"
    "eastus2"          = "eus2"
    "Central US"       = "cus"
    "centralus"        = "cus"
    "North Central US" = "ncus"
    "northcentralus"   = "ncus"
    "South Central US" = "scus"
    "southcentralus"   = "scus"
    "West US"          = "wus"
    "westus"           = "wus"
    "West US 2"        = "wus2"
    "westus2"          = "wus2"
    "West US 3"        = "wus3"
    "westus3"          = "wus3"
    "Canada Central"   = "cac"
    "canadacentral"    = "cac"
    "Canada East"      = "cae"
    "canadaeast"       = "cae"
    "Brazil South"     = "brs"
    "brazilsouth"      = "brs"
    "Brazil Southeast" = "brse"
    "brazilsoutheast"  = "brse"

    # Asia
    "East Asia"      = "ea"
    "eastasia"       = "ea"
    "Southeast Asia" = "sea"
    "southeastasia"  = "sea"
    "Central India"  = "cin"
    "centralindia"   = "cin"
    "South India"    = "sin"
    "southindia"     = "sin"
    "West India"     = "win"
    "westindia"      = "win"
    "Japan East"     = "jpe"
    "japaneast"      = "jpe"
    "Japan West"     = "jpw"
    "japanwest"      = "jpw"
    "Korea Central"  = "korc"
    "koreacentral"   = "korc"
    "Korea South"    = "kors"
    "koreasouth"     = "kors"
    "China East"     = "che"
    "chinaeast"      = "che"
    "China East 2"   = "che2"
    "chinaeast2"     = "che2"
    "China North"    = "chn"
    "chinanorth"     = "chn"
    "China North 2"  = "chn2"
    "chinanorth2"    = "chn2"

    # Australia
    "Australia East"      = "aue"
    "australiaeast"       = "aue"
    "Australia Southeast" = "ause"
    "australiasoutheast"  = "ause"
    "Australia Central"   = "auc"
    "australiacentral"    = "auc"
    "Australia Central 2" = "auc2"
    "australiacentral2"   = "auc2"

    # Africa
    "South Africa North" = "san"
    "southafricanorth"   = "san"
    "South Africa West"  = "saw"
    "southafricawest"    = "saw"

    # Middle East
    "UAE North"      = "uaen"
    "uaenorth"       = "uaen"
    "UAE Central"    = "uaec"
    "uaecentral"     = "uaec"
    "Qatar Central"  = "qatc"
    "qatarcentral"   = "qatc"
    "Israel Central" = "ilc"
    "israelcentral"  = "ilc"

    # Misc / Gov (if needed)
    "US Gov Virginia" = "usgv"
    "usgovvirginia"   = "usgv"
    "US Gov Arizona"  = "usga"
    "usgovarizona"    = "usga"
  }

  # We can use this to get the location abbreviation from the location name, use it to name resources
  location_abbreviation = lookup(local.location_abbreviations, var.location, "")

  # Flatten namespace node pools - only create if node_pool is defined
  namespace_node_pools = {
    for ns_name, ns_obj in var.k8s_cluster.namespaces != null ? var.k8s_cluster.namespaces : {} :
    ns_name => ns_obj.node_pool
    if ns_obj.node_pool != null
  }

  apps_flat = flatten([
    for ns_name, ns_obj in var.k8s_cluster.namespaces != null ? var.k8s_cluster.namespaces : {} : [
      for app_name, app in ns_obj.apps : {
        namespace  = ns_name
        app_name   = app_name
        repository = app.repository
        deployment = app.deployment
        service    = app.service
        ingress    = lookup(app, "ingress", null)
        tls        = try(app.tls, null)
        secrets    = try(app.secrets, null)
      }
    ]
  ])

  # Apps with Key Vault secrets
  apps_with_secrets = {
    for ns_name, ns in var.k8s_cluster.namespaces != null ? var.k8s_cluster.namespaces : {} :
    ns_name => {
      for app_name, app in ns.apps :
      app_name => app.secrets
      if try(app.secrets, null) != null
    }
  }

  flat_apps_secrets = merge([
    for ns_name, apps in local.apps_with_secrets : {
      for app_name, secrets in apps :
      "${ns_name}-${app_name}" => {
        namespace         = ns_name
        app_name          = app_name
        secret_name       = secrets.secret_name
        key_vault_secrets = secrets.key_vault_secrets
      }
    }
  ]...)

  apps_with_tls = {
    for ns_name, ns in var.k8s_cluster.namespaces != null ? var.k8s_cluster.namespaces : {} :
    ns_name => {
      for app_name, app in ns.apps :
      app_name => try(app.tls, null)
      if try(app.tls, null) != null && try(app.tls.certificate_name, null) != null
    }
  }

  flat_apps_tls = merge([
    for ns_name, apps in local.apps_with_tls : {
      for app_name, tls in apps :
      "${ns_name}-${app_name}" => {
        namespace        = ns_name
        app_name         = app_name
        certificate_name = tls.certificate_name
        secret_name      = lookup(tls, "secret_name", null)
      }
    }
  ]...)

  apps_with_ingress = {
    for ns_name, ns in var.k8s_cluster.namespaces != null ? var.k8s_cluster.namespaces : {} :
    ns_name => {
      for app_name, app in ns.apps :
      app_name => app
      if try(app.ingress.host, "") != ""
    }
  }

  flat_apps_ingress = merge(
    [
      for ns_name, apps in local.apps_with_ingress : {
        for app_name, app in apps :
        "${ns_name}-${app_name}" => {
          namespace    = ns_name
          app_name     = app_name
          host         = app.ingress.host
          path         = app.ingress.path
          service_name = app_name
          service_port = app.service.port
          tls_secret   = try(app.tls.secret_name, null)
          annotations  = try(app.ingress.annotations, {})
        }
      }
    ]...
  )
}
