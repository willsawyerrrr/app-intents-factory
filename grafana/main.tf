terraform {
  required_version = "~> 1.17"

  cloud {
    organization = "willsawyerrrr-dev"

    workspaces {
      name = "app-intents-factory-grafana"
    }
  }

  required_providers {
    grafana = {
      source  = "grafana/grafana"
      version = "~> 5.3"
    }
  }
}

provider "grafana" {
  url = "https://willsawyerrrrdev.grafana.net"
}

# Every `service.name` App Intents Factory sends telemetry as, in namespace `app-intents-factory`.
locals {
  services = {
    "ios" = "native"
  }
}

module "service" {
  source   = "git::https://github.com/willsawyerrrr/platform.git//terraform/modules/grafana-service?ref=main"
  for_each = local.services

  service_namespace = "app-intents-factory"
  service_name      = each.key
  kind              = each.value
  folder_uid        = "services"
}

module "app" {
  source = "git::https://github.com/willsawyerrrr/platform.git//terraform/modules/grafana-app?ref=main"

  service_namespace = "app-intents-factory"
  title             = "App Intents Factory"
  services          = local.services
  folder_uid        = "services"
}

moved {
  from = module.ios
  to   = module.service["ios"]
}
