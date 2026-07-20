# outputs.tf — terraform-google-network-security-firewall-endpoint
#
# `self_link` IS emitted: confirmed present in the live Attributes Reference ("Server-defined URL
# of this resource"), a deliberate contrast
# with this module's `terraform-google-network-security-address-group` sibling, which has no self_link
# attribute at all. Ordering follows this suite's primary_output convention: id, then self_link,
# then name, then informational/child-projection outputs.

output "id" {
 description = "google_network_security_firewall_endpoint.this id — {{parent}}/locations/{{location}}/firewallEndpoints/{{name}} (confirmed against the live schema). Consume this from a companion terraform-google-network-security-firewall-endpoint-association's `firewall_endpoint` input to activate live traffic inspection."
 value = google_network_security_firewall_endpoint.this.id
}

output "self_link" {
 description = "Server-defined URL of this firewall endpoint (confirmed present in the live schema — do not assume this resource lacks a self_link)."
 value = google_network_security_firewall_endpoint.this.self_link
}

output "name" {
 description = "The firewall endpoint's name, as supplied."
 value = google_network_security_firewall_endpoint.this.name
}

output "state" {
 description = "The current state of the firewall endpoint, as reported by the API (informational/read-only)."
 value = google_network_security_firewall_endpoint.this.state
}

output "associated_networks" {
 description = "List of networks (format projects/{project}/global/networks/{name}) associated with this endpoint in its local zone — a projection of FirewallEndpointAssociations pointing at this endpoint. NOTE: this will be an empty list immediately after this module's own apply — a network only appears here once a companion terraform-google-network-security-firewall-endpoint-association resource exists AND its traffic routing is fully configured (informational/read-only; not something this module itself populates)."
 value = google_network_security_firewall_endpoint.this.associated_networks
}
