# SCOPE.md — terraform-google-network-security-firewall-endpoint

## Design intent

Provisions a single `google_network_security_firewall_endpoint` — the actual Cloud NGFW
**Enterprise-tier** layer-7 inspection engine, deployed per-zone, org- or project-scoped via the
required `parent` argument. This module creates the inspection engine **only**. A separate
`terraform-google-network-security-firewall-endpoint-association` resource then wires a specific VPC
network to this endpoint's `id`, which is what actually activates live traffic inspection — this
module alone has no effect on any network's traffic until that companion association exists. This
is a **standalone** module per this module suite's composite-module convention: a single keystone resource, no natural
`for_each`-managed child collection.

> 💰 **Cost-safety note, restated from variables.tf**: this resource incurs Cloud NGFW
> Enterprise-tier billing the moment it exists, regardless of traffic volume — it is a real,
> standing per-zone appliance, not a pay-per-request API object. Confirm Enterprise-tier Cloud
> Firewall is an intentional, budgeted choice before applying this module.

## In scope

- `google_network_security_firewall_endpoint.this` — single keystone resource, standalone (no
  child collection).

## Out of scope / consumed by id

- The association that actually routes a VPC network's traffic through this endpoint — owned by
  `terraform-google-network-security-firewall-endpoint-association`, which consumes this module's `id`
  output via its own `firewall_endpoint` argument (confirmed `.id`, not `.self_link`, per that
  module's own live Example Usage block).
- The VPC network itself — owned by `terraform-google-vpc-network`; this module has no direct
  relationship to any network, only an indirect one via the association above.
- The IAM binding granting access to manage or reference this firewall endpoint —
  `terraform-google-project-iam-bindings` / a dedicated
  `google_network_security_firewall_endpoint_iam_member` usage, not created here (this catalog's
  additive-IAM-only rule).
- The `google_network_security_tls_inspection_policy` resource is unrelated to this endpoint
  directly (it attaches to the association, not the endpoint) and is not modeled anywhere in this
  catalog yet — noted for completeness, not a gap of this module.

## Consumes

| Input | Type | Source module |
|---|---|---|
| _(none — this is a foundational security module; every input is caller-supplied literal configuration, not a cross-module reference)_ | | |

## 🔑 Required IAM Roles

- **`roles/networksecurity.admin`** on the target project or organization (whichever scope
  `var.parent` targets) — grants create/update/delete on Firewall Endpoints, among other
  `networksecurity.*` permissions.

  **Confirmation status — explicit, not a compliance-ready fact.** This role is the one given in
  this module's authoring brief. Consistent with the `terraform-google-network-security-address-group`
  precedent, this session could **not** independently re-confirm a more granular predefined IAM
  role name specifically scoped to firewall-endpoint management (as opposed to the broader
  `networksecurity.admin` role) against a live IAM predefined-roles reference. Neither the
  Terraform resource doc for `google_network_security_firewall_endpoint` nor any other source
  available this session cites a narrower role by name. `roles/networksecurity.admin` is used here
  as the documented fallback given in the brief — re-verify against a current predefined-roles
  reference (e.g. `docs.cloud.google.com/iam/docs/roles-permissions/networksecurity` or
  `gcloud iam roles describe`) before citing this role in a compliance artifact.

## ☁️ GCP Prerequisites

- `networksecurity.googleapis.com` API enabled on the target project (via
  `terraform-google-project-services`, applied before this module).
- **User ADC + `user_project_override` provider-configuration requirement** (quoted verbatim from
  the live provider doc): *"If you are using User ADCs (Application Default Credentials) with this
  resource, you must specify a `billing_project_id` and set `user_project_override` to true in the
  provider configuration. Otherwise the ACM API will return a 403 error. Your account must have the
  `serviceusage.services.use` permission on the `billing_project_id` you defined."* This is a
  caller `google` provider-block concern, not a module variable — `billing_project_id` is this
  module's own variable, but `user_project_override` is not and cannot be exposed here.
- **Cost-safety prerequisite, not merely a technical one**: confirm Cloud NGFW Enterprise-tier is
  an intentional, budgeted product choice for the target organization/project before applying —
  this resource is billed standing infrastructure, not a pay-per-request primitive.
- No org-policy constraint specific to Firewall Endpoints is documented beyond the standard
  `constraints/gcp.resourceLocations` concern that applies to any zone-scoped resource — confirm
  the intended `location` (zone) is permitted if that constraint is set at the org/folder level.

## Emits

| Output | Description | Consumed by |
|---|---|---|
| `id` | `{{parent}}/locations/{{location}}/firewallEndpoints/{{name}}` (confirmed against the live schema) | `terraform-google-network-security-firewall-endpoint-association`'s `firewall_endpoint` input (`.id`, not `.self_link` — see that module's own brief) |
| `self_link` | Server-defined URL of this resource (confirmed present — a deliberate contrast with the `address-group` sibling, which has none) | Diagnostic/reference use; no current sibling module consumes this form |
| `name` | The firewall endpoint's name, as supplied | Diagnostic/reference use |
| `state` | Current API-reported state of the endpoint (informational, read-only) | Diagnostic/reference use |
| `associated_networks` | List of networks associated with this endpoint in its zone — a projection of FirewallEndpointAssociations; **empty until a companion `terraform-google-network-security-firewall-endpoint-association` exists AND its traffic routing is fully configured** | Diagnostic/reference use; confirms activation status post-association |

## Provider gotchas

- **Confirmed org-OR-project dual `parent` form**, reproduced from the live doc's own two Example
  Usage blocks:
    - `parent = "organizations/123456789"` (org-scoped; `billing_project_id` also set, since
      org-scoped endpoints require it)
    - `parent = "projects/my-project-name"` (project-scoped; no `billing_project_id` needed)
  Unlike `terraform-google-network-security-address-group`'s own `parent` (Optional, defaultable to
  `null`), this resource's live Argument Reference marks `parent` `(Required)` outright — there is
  no "infer from provider configuration" fallback documented for this resource. This module models
  `parent` as REQUIRED.
- **`billing_project_id` is conditionally required, not caught at plan time.** Required for
  organization-scoped endpoints; optional (but must match the endpoint's own project if set) for
  project-scoped endpoints. This module cannot cross-validate `parent`'s scope against
  `billing_project_id` being non-null at `plan` time — an org-scoped endpoint missing
  `billing_project_id` passes `validate`/`fmt` cleanly and is rejected only at `apply`.
- **`location` is a zone, not a region** — confirmed from both the live argument text ("The
  location (zone) of the firewall endpoint") and both Example Usage blocks (`"us-central1-a"`).
- **Timeouts default to 60 minutes for create/update/delete** — 3x this library's other
  `network_security_*` modules' 20-minute defaults (e.g. `address-group`). This reflects a real,
  per-zone deployed appliance, not an API-only object.
- **`self_link` IS present** on this resource — do not assume every `network_security_*` sibling
  lacks one; `address-group` lacks it, this resource does not.
- **`associated_networks` is a read-only projection with delayed population.** It is empty
  immediately after this module's own apply and only reflects a network once a companion
  `terraform-google-network-security-firewall-endpoint-association` exists and its traffic routing is
  fully configured — do not interpret an empty list as an error on this module's own apply.
- `name`, `location`, and `parent` are all part of this resource's own `id`
  (`{{parent}}/locations/{{location}}/firewallEndpoints/{{name}}`) — changing any of them destroys
  and recreates the firewall endpoint, tearing down the deployed inspection appliance (this suite's
  blanket "project/region/zone/name are force-new on nearly every GCP resource" rule applies here).

## Design decisions

- `deletion_policy` defaults to `"PREVENT"` (this suite has no pre-existing firewall-endpoint row —
  added by this module as an extension), NOT the provider's own `"DELETE"` default, mirroring
  `terraform-google-kms-keyring` / `terraform-google-certificate-authority` / `terraform-google-iap-tunnel` /
  `terraform-google-network-security-address-group`'s identical reasoning: destroying a live Cloud NGFW
  inspection engine silently removes intrusion-prevention/layer-7 advanced protection coverage from
  every network associated to it, with real security/compliance blast radius, not merely a
  connectivity inconvenience.
- Mandatory cost-safety callout added at variables.tf's file header, SCOPE.md's Design intent, and
  the README's Design Principles as its own labeled row — this resource is genuinely expensive,
  standing, Enterprise-tier infrastructure, and the "empty call produces the safe resource" secure
  default principle cannot be read as "produces a free resource" here.
- No hardcoded `location` (zone) allow-list — consistent with this catalog's standing decision for
  `terraform-google-kms-keyring`/`terraform-google-certificate-authority`/`terraform-google-network-security-address-group`
  (GCP adds zones over time; a hardcoded list would go stale).
- No `project` variable — `parent` is the sole, schema-justified org/project scoping mechanism this
  module exposes, and it is REQUIRED (not optional, unlike the `address-group` sibling), matching
  this resource's own confirmed live schema.
