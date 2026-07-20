# variables.tf — terraform-google-network-security-firewall-endpoint
#
# Standalone module: single keystone `google_network_security_firewall_endpoint.this`, no
# `for_each`-managed child collection. Verified against the live `hashicorp/google ~> 7.0` schema
# (v7.39.0), cross-checked
# against the provider's own Argument Reference / Attributes Reference documentation — both sources
# agree):
#
# name (Required) string
# location (Required) string — a ZONE (e.g. "us-central1-a"), confirmed by both
# live Example Usage blocks; NOT a region.
# parent (Required) string, "organizations/{organization_id}" OR
# "projects/{project_id}" — confirmed dual-form, see the
# MANDATORY design constraint below.
# labels (Optional) map(string), non-authoritative.
# billing_project_id (Optional) string — conditional requirement, see its own variable below.
# endpoint_settings (Optional) object, one field: jumbo_frames_enabled (Optional bool).
# deletion_policy (Optional) string, provider default "DELETE", enum DELETE|ABANDON|PREVENT.
# id (computed) {{parent}}/locations/{{location}}/firewallEndpoints/{{name}}
# self_link (computed) Server-defined URL of this resource — CONFIRMED PRESENT (do not assume
# this resource lacks a self_link, unlike its address-group sibling).
# Timeouts: create/update/delete ALL default to 60 minutes — confirmed against the live doc's own
# Timeouts section. This is 3x this library's other network_security_* modules' 20-minute
# defaults (address-group) and reinforces the framing below: this is a real, per-zone deployed
# Cloud NGFW inspection appliance, not an API-only policy object that provisions instantly.
#
# ------------------------------------------------------------------------------------------------
# MANDATORY COST-SAFETY CALLOUT — READ BEFORE PROVISIONING THIS RESOURCE.
#
# `google_network_security_firewall_endpoint` is a Cloud NGFW **Enterprise-tier** resource — a
# real, per-zone deployed layer-7 inspection appliance, not a lightweight, default-safe-to-provision
# primitive like a storage bucket or a service account. Provisioning this resource incurs
# Cloud NGFW Enterprise-tier billing REGARDLESS OF TRAFFIC VOLUME — the appliance is billed for
# existing, not for what it inspects, mirroring the cost-safety framing this catalog already applies
# to `terraform-google-vertex-ai-featurestore`'s online-serving nodes and `terraform-google-spanner-instance`'s
# instance capacity (standing infrastructure billed the instant it exists, not pay-per-request).
# Confirm Enterprise-tier Cloud Firewall is an intentional, budgeted choice — not an incidental
# side effect of wiring up a firewall-policy composition — before applying this module. This same
# callout is echoed prominently in the README's Design Principles section, as its own labeled row,
# not folded into the deletion_policy row below.
# ------------------------------------------------------------------------------------------------
# MANDATORY SCOPING DESIGN CONSTRAINT — `parent` is REQUIRED, not optional:
#
# Unlike `terraform-google-network-security-address-group`'s `parent` (Optional in that resource's own
# schema, defaultable to `null`), this resource's live Argument Reference marks `parent` as
# `(Required)` outright — there is no "infer the project from the provider configuration" fallback
# documented for this resource. `parent` is exposed below as a REQUIRED string, validated with
# `can(regex("^(organizations|projects)/[^/]+$", var.parent))`, confirmed dual-form directly from
# the live doc's own two Example Usage blocks:
#
# "Network Security Firewall Endpoint Basic": parent = "organizations/123456789"
# (with billing_project_id set — org-scoped endpoints require it, see billing_project_id below)
# "Network Security Firewall Endpoint Project": parent = "projects/my-project-name"
# (no billing_project_id needed, since it can only optionally be set to match the endpoint's
# own project)
#
# This module does NOT also expose a generic `project` variable — this resource's schema has no
# such conflicting/generic project argument at all; `parent` is the only scoping input this
# resource accepts.
# ------------------------------------------------------------------------------------------------

variable "name" {
 description = <<-EOT
 Name of the firewall endpoint resource (`google_network_security_firewall_endpoint.this.name`).
 Required, no default — confirmed against the live schema.

 **Force-new and part of this resource's own identity**: `name` is the final path segment of
 the resource's `id` (`{{parent}}/locations/{{location}}/firewallEndpoints/{{name}}`). There is
 no in-place rename; changing this value destroys and recreates the firewall endpoint,
 including tearing down the deployed Cloud NGFW inspection appliance and any companion
 `terraform-google-network-security-firewall-endpoint-association` reference to its id.
 EOT
 type = string

 validation {
 condition = length(trimspace(var.name)) > 0
 error_message = "name: must be a non-empty string — this is the required firewall endpoint resource name."
 }
}

variable "location" {
 description = <<-EOT
 Google Cloud **zone** for the firewall endpoint (`google_network_security_firewall_endpoint.this.location`)
 — e.g. `"us-central1-a"`. Required, no default. Confirmed ZONAL (not regional) directly from
 the live doc's own argument text ("The location (zone) of the firewall endpoint") and both live
 Example Usage blocks, which each set a zone-form value.

 Deliberately NOT validated against a hardcoded zone allow-list, consistent with this catalog's
 standing design decision for `terraform-google-kms-keyring`/`terraform-google-certificate-authority`/
 `terraform-google-network-security-address-group`'s own `location` variables — GCP adds zones over
 time, and a hardcoded list would go stale. An invalid or unavailable zone string is rejected by
 the API at `apply`, not caught by this library's plan-only `validate`/`fmt` gate.

 **Force-new**: `location` is part of the resource's own `id`; changing it destroys and
 recreates the firewall endpoint (a real, per-zone deployed inspection appliance — see the
 mandatory cost-safety callout at the top of this file).
 EOT
 type = string

 validation {
 condition = length(trimspace(var.location)) > 0
 error_message = "location: must be a non-empty string — this is a required zone (e.g. \"us-central1-a\"), not a region."
 }
}

variable "parent" {
 description = <<-EOT
 The parent this firewall endpoint belongs to. **Required** — confirmed `(Required)` in the
 live Argument Reference, with no "infer from provider configuration" fallback (a deliberate
 contrast with this module's `terraform-google-network-security-address-group` sibling, whose own
 `parent` argument is Optional and defaultable). Must be one of:

 - `"organizations/{organization_id}"` — an organization-scoped endpoint. Confirmed from the
 live doc's own "Network Security Firewall Endpoint Basic" example:
 `parent = "organizations/123456789"`
 Organization-scoped endpoints REQUIRE `billing_project_id` to also be set (see that
 variable below).

 - `"projects/{project_id}"` — a project-scoped endpoint. Confirmed from the live doc's own
 "Network Security Firewall Endpoint Project" example:
 `parent = "projects/my-project-name"`
 Project-scoped endpoints do not require `billing_project_id` (it may optionally be set,
 but must match the endpoint's own project if supplied).

 Treat `parent` as genuinely accepting BOTH forms — do not hardcode an organizations/-only (or
 projects/-only) assumption anywhere in this module.

 **Force-new**: `parent` is part of the resource's own `id`
 (`{{parent}}/locations/{{location}}/firewallEndpoints/{{name}}`); changing it destroys and
 recreates the firewall endpoint.

 This module does NOT also expose a generic `project` variable — this resource's schema has no
 such conflicting/generic project argument; `parent` is the only scoping input it accepts.
 EOT
 type = string

 validation {
 condition = can(regex("^(organizations|projects)/[^/]+$", var.parent))
 error_message = "parent: must match \"organizations/{organization_id}\" or \"projects/{project_id}\"."
 }
}

variable "billing_project_id" {
 description = <<-EOT
 Project to charge for the deployed firewall endpoint
 (`google_network_security_firewall_endpoint.this.billing_project_id`). Optional; defaults to
 `null`. Confirmed conditional requirement, verbatim from the live doc:

 "This field is required for organization-scoped endpoints. For project-scoped endpoints, it
 is optional but must match the endpoint's project if specified."

 Concretely: if `var.parent` is `"organizations/{organization_id}"`, this module cannot enforce
 the requirement at `plan` time (the value is caller-supplied and this library does not
 cross-validate `parent`'s scope against `billing_project_id` being non-null) — an omitted
 `billing_project_id` on an organization-scoped endpoint is accepted by `validate`/`fmt` but
 will be rejected by the API at `apply` (see README Troubleshooting). If `var.parent` is
 `"projects/{project_id}"`, this field may be left `null` (the project is inferred), or set to
 match the endpoint's own project — an explicit mismatch is a caller error the API rejects at
 `apply`, not something this module's plan-only posture can catch.

 **Cross-references the ADC warning**: if the caller authenticates via User ADCs (Application
 Default Credentials), the live doc's own warning states `billing_project_id` must be set AND
 `user_project_override = true` must be set on the `google` provider block itself, or the ACM
 API returns a 403. `user_project_override` is a provider-configuration concern, not a module
 variable — see providers.tf's file-level comment and README GCP Prerequisites/Troubleshooting.
 EOT
 type = string
 default = null
}

variable "endpoint_settings" {
 description = <<-EOT
 Settings for the firewall endpoint
 (`google_network_security_firewall_endpoint.this.endpoint_settings`). Optional; defaults to
 `null` (the provider's own unset behavior — no explicit endpoint_settings block emitted).
 Confirmed shape, a single nested block with exactly one field:

 {
 jumbo_frames_enabled = true # (Optional bool) — "Indicates whether Jumbo Frames are
 # enabled for the firewall endpoint."
 }

 Not force-new per the live doc (no ForceNew marker printed on this block or its nested field).
 EOT
 type = object({
 jumbo_frames_enabled = optional(bool)
 })
 default = null
}

variable "deletion_policy" {
 description = <<-EOT
 Whether Terraform is prevented from destroying the firewall endpoint. One of `"DELETE"`,
 `"ABANDON"`, or `"PREVENT"`. Confirmed present on `google_network_security_firewall_endpoint`
 in the live schema, provider default `"DELETE"`.

 **`deletion_policy` secure-by-default extension** (this suite has no pre-existing
 firewall-endpoint row — added by this module): defaults to `"PREVENT"` here, NOT the
 provider's own `"DELETE"` default, mirroring `terraform-google-kms-keyring` /
 `terraform-google-certificate-authority` / `terraform-google-iap-tunnel` /
 `terraform-google-network-security-address-group` / `terraform-google-network-security-security-profile`'s
 identical reasoning. This resource is the actual, per-zone deployed Cloud NGFW inspection
 engine — destroying it silently removes intrusion-prevention/layer-7 advanced protection
 coverage from every network associated to it (via a companion
 `terraform-google-network-security-firewall-endpoint-association`), with real security/compliance
 blast radius, not merely a network-connectivity inconvenience. Set `"DELETE"` to accept the
 provider's native destroy semantics, or `"ABANDON"` to remove the endpoint from Terraform state
 without calling the delete API.
 EOT
 type = string
 default = "PREVENT"

 validation {
 condition = contains(["DELETE", "ABANDON", "PREVENT"], var.deletion_policy)
 error_message = "deletion_policy: must be one of \"DELETE\", \"ABANDON\", or \"PREVENT\"."
 }
}

variable "labels" {
 description = <<-EOT
 Labels applied to the firewall endpoint. Confirmed present on
 `google_network_security_firewall_endpoint` in the live schema — non-authoritative per the
 provider (this module only manages the labels present in its own configuration; see the
 `effective_labels`/`terraform_labels` computed attributes for the full merged view). GCP label
 keys/values must be lowercase; contain only lowercase letters, numbers, underscores, or
 hyphens; and be 63 characters or fewer each. Keys must start with a lowercase letter.
 EOT
 type = map(string)
 default = {}

 validation {
 condition = alltrue([
 for k, v in var.labels: can(regex("^[a-z][a-z0-9_-]{0,62}$", k)) && can(regex("^[a-z0-9_-]{0,63}$", v))
 ])
 error_message = "labels: keys must start with a lowercase letter and contain only lowercase letters, numbers, underscores, or hyphens (max 63 chars); values must match the same character set (max 63 chars)."
 }
}

variable "timeouts" {
 description = <<-EOT
 Optional create/update/delete timeouts for `google_network_security_firewall_endpoint.this`.
 Confirmed against the live doc's own Timeouts section: this resource supports all three
 operations, each defaulting to **60 minutes** — 3x this library's other `network_security_*`
 modules' 20-minute defaults (e.g. `terraform-google-network-security-address-group`). This is not an
 inconsistency to "fix"; it reflects that this resource provisions a real, per-zone deployed
 Cloud NGFW inspection appliance, not an API-only policy object — reinforcing the mandatory
 cost-safety framing at the top of this file. Override only if a specific environment's
 provisioning is known to reliably exceed 60 minutes, or to intentionally shorten the window
 (e.g. in a CI plan-gate context).
 EOT
 type = object({
 create = optional(string)
 update = optional(string)
 delete = optional(string)
 })
 default = null
}
