# main.tf — terraform-google-network-security-firewall-endpoint
#
# Standalone module: single keystone resource `this`, no natural
# for_each-managed child collection. This module deploys ONLY the Cloud NGFW Enterprise-tier
# firewall endpoint (the layer-7 inspection appliance itself) — it never creates the association
# that actually routes a VPC network's traffic through it. See SCOPE.md / README "Where this fits".
# A companion `terraform-google-network-security-firewall-endpoint-association` resource wires this
# module's `id` output to a specific network to activate live traffic inspection.
#
# Does NOT emit a `project` argument (this resource's schema has none — only `parent`, its genuine
# org/project scoping mechanism; see variables.tf's file-level MANDATORY scoping design constraint
# comment).

resource "google_network_security_firewall_endpoint" "this" {
 name = var.name
 location = var.location
 parent = var.parent

 billing_project_id = try(var.billing_project_id, null)

 deletion_policy = var.deletion_policy
 labels = var.labels

 dynamic "endpoint_settings" {
 for_each = var.endpoint_settings != null ? [var.endpoint_settings]: []
 content {
 jumbo_frames_enabled = try(endpoint_settings.value.jumbo_frames_enabled, null)
 }
 }

 dynamic "timeouts" {
 for_each = var.timeouts != null ? [var.timeouts]: []
 content {
 create = try(timeouts.value.create, null)
 update = try(timeouts.value.update, null)
 delete = try(timeouts.value.delete, null)
 }
 }
}
