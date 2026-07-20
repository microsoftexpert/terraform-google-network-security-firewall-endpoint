# providers.tf — terraform-google-network-security-firewall-endpoint
#
# No provider {} block — the caller's root module configures `google` (project, region/zone,
# authentication via ADC, Workload Identity Federation, or a service account key supplied
# out-of-band). See this suite's Authentication model convention.
#
# NOTE (this resource specifically, not a general library concern): the live provider doc's own
# warning states that a caller using User ADCs with this resource must set `billing_project_id`
# (this module's own variable — see variables.tf) AND set `user_project_override = true` on the
# `google` provider block itself, or the ACM API returns a 403. `user_project_override` is a
# provider-configuration argument, not a module variable — document it here and in the README GCP
# Prerequisites / Troubleshooting sections, never attempt to expose it as an input.

terraform {
 required_version = ">= 1.12.0"

 required_providers {
 google = {
 source = "hashicorp/google"
 version = "~> 7.0"
 }
 }
}
