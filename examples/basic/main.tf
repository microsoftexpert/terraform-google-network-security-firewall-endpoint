# Basic example — matches the README Quick Start (organization-scoped form).
#
# The caller's root module is responsible for configuring the `google` provider (ADC, WIF, or a
# service-account key per our authentication model); this example intentionally omits a
# `provider "google" {}` block for the same reason the module itself omits one.
#
# COST-SAFETY NOTE: applying this example provisions billed Cloud NGFW Enterprise-tier
# infrastructure regardless of traffic volume — see the module README's cost-safety callout before
# running this against a real project.

terraform {
 required_version = ">= 1.12.0"

 required_providers {
 google = {
 source = "hashicorp/google"
 version = "~> 7.0"
 }
 }
}

module "ngfw_endpoint" {
 source = "git::https://github.com/microsoftexpert/terraform-google-network-security-firewall-endpoint.git?ref=v1.0.0"

 name = "casey-ngfw-endpoint-uc1a"
 location = "us-central1-a"
 parent = "organizations/123456789"
 billing_project_id = "casey-prod-networking"
}

output "ngfw_endpoint_id" {
 value = module.ngfw_endpoint.id
}

output "ngfw_endpoint_self_link" {
 value = module.ngfw_endpoint.self_link
}

output "ngfw_endpoint_name" {
 value = module.ngfw_endpoint.name
}
