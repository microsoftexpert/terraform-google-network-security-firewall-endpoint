# ☁️ Google Cloud **Network Security Firewall Endpoint** Terraform Module

> Deploys a single Cloud NGFW **Enterprise-tier** layer-7 inspection engine
> (`google_network_security_firewall_endpoint`), per-zone, org- or project-scoped. Targets
> `hashicorp/google ~> 7.0`, Terraform `>= 1.12.0`.

![Terraform](https://img.shields.io/badge/Terraform-%3E%3D1.12.0-7B42BC?logo=terraform&logoColor=white)
![Google Provider](https://img.shields.io/badge/google-~%3E7.0-4285F4?logo=googlecloud&logoColor=white)
![Module Version](https://img.shields.io/badge/module-v1.0.0-1F6FEB)
![Module Type](https://img.shields.io/badge/type-standalone-8957E5)
![Resources](https://img.shields.io/badge/resources-1-2E7D32)
![Posture](https://img.shields.io/badge/posture-plan--only-174EA6)
![Cost Tier](https://img.shields.io/badge/cost-Cloud%20NGFW%20Enterprise--tier%20billing-B71C1C)

---

## 🧩 Overview

> 💰 **Cost-safety callout — read this before anything else.** This module provisions a real,
> per-zone deployed Cloud NGFW **Enterprise-tier** inspection appliance. It incurs Enterprise-tier
> billing **the moment it exists, regardless of traffic volume** — this is standing infrastructure,
> not a pay-per-request API object. Confirm Enterprise-tier Cloud Firewall is an intentional,
> budgeted choice for the target organization/project before applying. See 🧱 Design Principles for
> this callout as its own labeled row, distinct from the `deletion_policy` secure default.

- 🧱 Creates one `google_network_security_firewall_endpoint.this` — the actual Cloud NGFW
 inspection engine instance, not a lightweight policy object.
- 🌍 `location` is **required** and is a **zone** (e.g. `"us-central1-a"`), confirmed by both live
 Example Usage blocks — not a region.
- 🏢 `parent` is **required** (unlike its `address-group` sibling, whose own `parent` is Optional)
 — either `organizations/{organization_id}` or `projects/{project_id}`, confirmed dual-form
 directly from the live doc's own two Example Usage blocks.
- 💳 `billing_project_id` is conditionally required: mandatory for organization-scoped endpoints,
 optional (but must match) for project-scoped endpoints.
- 🔗 `self_link` **is** emitted by this resource — a deliberate contrast with the `address-group`
 sibling module, which has no `self_link` at all.
- 🔒 `deletion_policy` defaults to `"PREVENT"` — a documented secure-default extension
 (the provider's own default is `"DELETE"`) — because this resource is the live inspection engine
 every associated network depends on for layer-7 coverage.
- ⏱️ `create`/`update`/`delete` timeouts all default to **60 minutes** — 3x this library's other
 `network_security_*` modules' 20-minute defaults, reflecting a real appliance deployment.
- 🚫 This module creates the inspection engine **only** — it never wires any network to it. A
 companion `terraform-google-network-security-firewall-endpoint-association` resource, applied
 separately, consumes this module's `id` to actually activate traffic inspection.

> 💡 **Why it matters:** a firewall endpoint alone does nothing for live traffic — it is inert
> until a companion association resource routes a specific VPC network's zonal workload traffic
> through it. Modeling `parent` as required (matching this resource's own confirmed schema, unlike
> the optional `parent` on the `address-group` sibling) and defaulting `deletion_policy` to
> `"PREVENT"` both protect against the two most consequential authoring mistakes: an
> incorrectly-scoped endpoint, and an accidental destroy that silently removes intrusion-prevention
> coverage from every associated network.

---

## ❤️ Support this project

If these Terraform modules have been helpful to you or your organization, I'd appreciate your support in any of the following ways:

- ⭐ **Star this repository** to help others discover this Terraform module.
- 🤝 **Connect with me on LinkedIn:** [linkedin.com/in/microsoftexpert](https://www.linkedin.com/in/microsoftexpert)
- ☕ **Buy me a coffee:** [buymeacoffee.com/microsoftexpert](https://buymeacoffee.com/microsoftexpert)

Whether it's a star, a professional connection, or a coffee, every gesture helps keep these modules actively maintained and continually improving. Thank you for being part of the community!

---

## 🗺️ Where this fits

```mermaid
flowchart LR
 THIS["terraform-google-network-security-firewall-endpoint<br/>(this module)"]:::thisModule
 ASSOC["terraform-google-network-security-firewall-endpoint-association<br/>(mandatory, separately-applied activation)"]:::keystone
 VPC["terraform-google-vpc-network<br/>(eventual, indirect consumer)"]:::sibling

 THIS -- "id -> firewall_endpoint (required, separate apply)" --> ASSOC
 VPC -- "id -> network (required, separate apply)" --> ASSOC

 classDef keystone fill:#174EA6,color:#ffffff,stroke:#174EA6;
 classDef thisModule fill:#4285F4,color:#ffffff,stroke:#4285F4;
 classDef sibling fill:#E8EAED,color:#202124,stroke:#9AA0A6;
```

`terraform-google-network-security-firewall-endpoint-association` is drawn as the **mandatory,
separately-applied companion** that actually activates inspection for a network — this module
alone does nothing for live traffic until that association exists. `terraform-google-vpc-network` is
shown as the **eventual, indirect consumer**: it never references this module directly, only via
the association's own `network` input. Both edges are labeled "required, separate apply" — neither
is optional if the goal is working traffic inspection, but each is genuinely a distinct Terraform
apply, not a child resource of this module.

---

## 🧬 What this builds

```mermaid
flowchart TB
 VARS["Inputs<br/>name, location, parent,<br/>billing_project_id, endpoint_settings,<br/>deletion_policy, labels, timeouts"]:::io
 RES["google_network_security_firewall_endpoint.this<br/>(keystone)"]:::thisModule
 OUT1["id"]:::io
 OUT2["self_link"]:::io
 OUT3["name"]:::io
 OUT4["state"]:::io
 OUT5["associated_networks<br/>(empty until association exists)"]:::io

 VARS --> RES
 RES -- "id" --> OUT1
 RES -- "self_link" --> OUT2
 RES -- "name" --> OUT3
 RES -- "state" --> OUT4
 RES -- "associated_networks" --> OUT5

 classDef keystone fill:#174EA6,color:#ffffff,stroke:#174EA6;
 classDef thisModule fill:#4285F4,color:#ffffff,stroke:#4285F4;
 classDef io fill:#E8EAED,color:#202124,stroke:#9AA0A6;
```

**Resource inventory**: `google_network_security_firewall_endpoint.this` only — a single keystone,
standalone, no `for_each`-managed child collection.

| Resource | Address | Cardinality |
|---|---|---|
| `google_network_security_firewall_endpoint` | `google_network_security_firewall_endpoint.this` | Exactly 1 |

---

## ✅ Provider / Versions

| Requirement | Value |
|---|---|
| Terraform | `>= 1.12.0` |
| `hashicorp/google` provider | `~> 7.0` |
| Provider block | None — the caller configures `google` (project, region/zone, auth) |

**Schema notes that bite** (verified against `hashicorp/google` v7.39.0, cross-checked against the
provider's own Argument Reference / Attributes Reference documentation):

- **CONFIRMED — `parent` accepts BOTH organization and project forms.** The live doc's own two
 Example Usage blocks prove this directly: *"Network Security Firewall Endpoint Basic"* sets
 `parent = "organizations/123456789"` (with `billing_project_id` also set); *"Network Security
 Firewall Endpoint Project"* sets `parent = "projects/my-project-name"` (no `billing_project_id`
 needed). Do not hardcode an organizations-only assumption anywhere — `parent` is genuinely dual-
 form, and unlike the `address-group` sibling, it is **Required** here with no fallback default.
- **CONFIRMED — `self_link` IS present** in the Attributes Reference ("Server-defined URL of this
 resource"). Do not assume every `network_security_*` module in this catalog lacks a `self_link`
 — `address-group` does, this resource does not.
- **`billing_project_id` is conditionally required, invisible to this library's plan-only gate.**
 Required for organization-scoped endpoints; optional (but must match the endpoint's own project)
 for project-scoped endpoints. This module cannot cross-validate `parent`'s scope against
 `billing_project_id` at `plan` time — a missing `billing_project_id` on an org-scoped endpoint
 passes `validate`/`fmt` cleanly and fails only at `apply`.
- **The ADC + `user_project_override` warning, quoted verbatim from the live doc**: *"If you are
 using User ADCs (Application Default Credentials) with this resource, you must specify a
 `billing_project_id` and set `user_project_override` to true in the provider configuration.
 Otherwise the ACM API will return a 403 error. Your account must have the
 `serviceusage.services.use` permission on the `billing_project_id` you defined."* `billing_project_id`
 is this module's own variable; `user_project_override` is a `google` provider-block argument the
 caller's root module must set — this module cannot expose it.
- **`location` is a zone, not a region.** Confirmed from the argument text ("The location (zone) of
 the firewall endpoint") and both Example Usage blocks (`"us-central1-a"`).
- **Timeouts default to 60 minutes for create/update/delete** — 3x this library's other
 `network_security_*` modules' 20-minute defaults (e.g. `address-group`). This is not an
 inconsistency; it reflects a real, per-zone deployed inspection appliance.
- **`associated_networks` is a delayed-population, read-only projection.** It is empty immediately
 after this module's own apply and only reflects a network once a companion
 `terraform-google-network-security-firewall-endpoint-association` exists and its traffic routing is
 fully configured.
- `name`, `location`, and `parent` are all force-new — each is part of the resource's own `id`
 (`{{parent}}/locations/{{location}}/firewallEndpoints/{{name}}`).

---

## 🔑 Required IAM Roles

- **`roles/networksecurity.admin`** on the target project or organization (whichever scope
 `var.parent` targets) — grants create/update/delete on Firewall Endpoints, among other
 `networksecurity.*` permissions.

> ℹ️ **Confirmation status, stated plainly.** This role is the one given in this module's authoring
> brief. Consistent with the `terraform-google-network-security-address-group` precedent, this session
> could **not** independently re-confirm a more granular predefined IAM role name scoped
> specifically to firewall-endpoint management (as opposed to the broader `networksecurity.admin`
> role) against a live IAM predefined-roles reference. `roles/networksecurity.admin` is used here
> as the documented fallback — re-verify against a current predefined-roles reference before citing
> either role name in a compliance artifact.

---

## ☁️ GCP Prerequisites

- `networksecurity.googleapis.com` API enabled on the target project (via
 `terraform-google-project-services`, applied before this module).

> ⚠️ **User ADC provider-configuration prerequisite.** Quoted verbatim from the live provider doc:
> *"If you are using User ADCs (Application Default Credentials) with this resource, you must
> specify a `billing_project_id` and set `user_project_override` to true in the provider
> configuration. Otherwise the ACM API will return a 403 error. Your account must have the
> `serviceusage.services.use` permission on the `billing_project_id` you defined."* Set
> `billing_project_id` on this module AND `user_project_override = true` on the caller's `google`
> provider block, or switch to Workload Identity Federation per this suite's authentication-model convention.

> 💰 **Cost-safety prerequisite.** Confirm Cloud NGFW Enterprise-tier is an intentional, budgeted
> product choice for the target organization/project before applying — this resource bills as
> standing infrastructure the instant it exists, independent of traffic volume.

- No org-policy constraint specific to Firewall Endpoints is documented beyond the standard
 `constraints/gcp.resourceLocations` concern that applies to any zone-scoped resource.

---

## 📁 Module Structure

```
terraform-google-network-security-firewall-endpoint/
├── providers.tf # required_providers (hashicorp/google ~> 7.0) + required_version — no provider {} block
├── variables.tf # name, location, parent, billing_project_id, endpoint_settings, deletion_policy, labels, timeouts
├── main.tf # google_network_security_firewall_endpoint.this
├── outputs.tf # id, self_link, name, state, associated_networks
├── README.md # this file
├── SCOPE.md # lightweight cross-module contract
└── examples/ # runnable example matching the Quick Start below
```

---

## ⚙️ Quick Start

```hcl
# Organization-scoped firewall endpoint (billing_project_id required for org scope).
module "ngfw_endpoint" {
  source = "git::https://github.com/microsoftexpert/terraform-google-network-security-firewall-endpoint.git?ref=v1.0.0"

  name               = "casey-ngfw-endpoint-uc1a"
  location           = "us-central1-a"
  parent             = "organizations/123456789"
  billing_project_id = "casey-prod-networking"
}

# Project-scoped alternative — comment only, do not apply both against the same name/location:
#
# module "ngfw_endpoint" {
# source = "git::https://github.com/microsoftexpert/terraform-google-network-security-firewall-endpoint.git?ref=v1.0.0"
#
# name = "casey-ngfw-endpoint-uc1a"
# location = "us-central1-a"
# parent = "projects/casey-prod-networking"
# # billing_project_id omitted — optional for project scope, inferred to match the endpoint's own project
# }
```

> 💰 Both forms provision billed Cloud NGFW Enterprise-tier infrastructure the moment they exist —
> see the cost-safety callout above before applying either.

The caller's root module configures the `google` provider (project, region/zone, and authentication
via ADC, Workload Identity Federation, or a service account key supplied out-of-band) — this module
accepts none of those as variables (only `parent`/`location`, this resource's own schema-required
scoping/location arguments).

---

## 🔌 Cross-Module Contract

**Consumes**

| Input | Type | Source module |
|---|---|---|
| _(none required)_ — every input is caller-supplied literal configuration | | |

**Emits**

| Output | Description | Consumed by |
|---|---|---|
| `id` | `{{parent}}/locations/{{location}}/firewallEndpoints/{{name}}` | `terraform-google-network-security-firewall-endpoint-association`'s `firewall_endpoint` input |
| `self_link` | Server-defined URL of this resource | Diagnostic/reference use |
| `name` | The firewall endpoint's name, as supplied | Diagnostic/reference use |
| `state` | Current API-reported state (informational) | Diagnostic/reference use |
| `associated_networks` | Networks associated in this zone; empty until an association exists | Diagnostic — confirms post-association activation |

---

## 📚 Example Library

<details><summary><strong>1 · Minimal project-scoped endpoint</strong></summary>

```hcl
module "ngfw_endpoint" {
  source = "git::https://github.com/microsoftexpert/terraform-google-network-security-firewall-endpoint.git?ref=v1.0.0"

  name     = "casey-ngfw-endpoint-uc1a"
  location = "us-central1-a"
  parent   = "projects/casey-prod-networking"
}
```

> 💰 This is still a billed Cloud NGFW Enterprise-tier appliance the instant it applies — the
> minimal required-fields form does not make it free. `billing_project_id` is omitted; the project
> is inferred to match the endpoint's own project (project scope only — see the doc's own
> conditional requirement).
</details>

<details><summary><strong>2 · Organization-scoped endpoint with <code>billing_project_id</code></strong></summary>

```hcl
module "ngfw_org_endpoint" {
  source = "git::https://github.com/microsoftexpert/terraform-google-network-security-firewall-endpoint.git?ref=v1.0.0"

  name               = "casey-org-ngfw-endpoint-uc1a"
  location           = "us-central1-a"
  parent             = "organizations/123456789"
  billing_project_id = "casey-prod-networking"
}
```

> 💰 Organization-scoped endpoints **require** `billing_project_id` per the confirmed live doc
> text — omitting it here passes `validate`/`fmt` cleanly but is rejected by the API at `apply`.
> This remains billed Enterprise-tier infrastructure regardless of scope.
</details>

<details><summary><strong>3 · Project-scoped endpoint with explicit matching <code>billing_project_id</code></strong></summary>

```hcl
module "ngfw_endpoint_explicit_billing" {
  source = "git::https://github.com/microsoftexpert/terraform-google-network-security-firewall-endpoint.git?ref=v1.0.0"

  name               = "casey-ngfw-endpoint-use1b"
  location           = "us-east1-b"
  parent             = "projects/casey-prod-networking"
  billing_project_id = "casey-prod-networking"
}
```

> ℹ️ For a project-scoped endpoint, `billing_project_id` is optional — but if supplied, it **must
> match** the endpoint's own project (`casey-prod-networking` in both places here). A mismatch is a
> caller error the API rejects at `apply`, not something this module's plan-only posture catches.
</details>

<details><summary><strong>4 · Jumbo frames enabled via <code>endpoint_settings</code></strong></summary>

```hcl
module "ngfw_endpoint_jumbo" {
  source = "git::https://github.com/microsoftexpert/terraform-google-network-security-firewall-endpoint.git?ref=v1.0.0"

  name     = "casey-ngfw-endpoint-jumbo-uc1a"
  location = "us-central1-a"
  parent   = "projects/casey-prod-networking"

  endpoint_settings = {
    jumbo_frames_enabled = true
  }
}
```

> 💡 Enable this only if the associated network's own MTU configuration supports jumbo frames end
> to end — a mismatch is a real-world networking concern this module's `validate`/`fmt` gate cannot
> detect.
</details>

<details><summary><strong>5 · Jumbo frames explicitly disabled</strong></summary>

```hcl
module "ngfw_endpoint_standard_mtu" {
  source = "git::https://github.com/microsoftexpert/terraform-google-network-security-firewall-endpoint.git?ref=v1.0.0"

  name     = "casey-ngfw-endpoint-standard-uc1a"
  location = "us-central1-a"
  parent   = "projects/casey-prod-networking"

  endpoint_settings = {
    jumbo_frames_enabled = false
  }
}
```

> ℹ️ Explicit `false` is functionally equivalent to omitting `endpoint_settings` entirely, but
> useful when a caller wants the choice visible in configuration rather than implied by absence.
</details>

<details><summary><strong>6 · Relying on the default <code>deletion_policy = "PREVENT"</code></strong></summary>

```hcl
module "ngfw_endpoint_protected" {
  source = "git::https://github.com/microsoftexpert/terraform-google-network-security-firewall-endpoint.git?ref=v1.0.0"

  name     = "casey-ngfw-endpoint-protected-uc1a"
  location = "us-central1-a"
  parent   = "projects/casey-prod-networking"

  # deletion_policy omitted — defaults to "PREVENT"
}
```

> ℹ️ **Why this default exists:** `deletion_policy` defaults to `"PREVENT"` here, not the
> provider's own `"DELETE"` default — a secure-default extension mirroring
> `terraform-google-kms-keyring` / `terraform-google-certificate-authority` / `terraform-google-iap-tunnel` /
> `terraform-google-network-security-address-group`'s identical reasoning. This is the live inspection
> engine every associated network's layer-7 coverage depends on — an accidental destroy has real
> security/compliance blast radius, not merely a connectivity inconvenience.
</details>

<details><summary><strong>7 · <code>deletion_policy = "DELETE"</code> opt-out</strong></summary>

```hcl
module "ngfw_endpoint_scratch" {
  source = "git::https://github.com/microsoftexpert/terraform-google-network-security-firewall-endpoint.git?ref=v1.0.0"

  name            = "casey-ngfw-endpoint-scratch-uc1a"
  location        = "us-central1-a"
  parent          = "projects/casey-nonprod-sandbox"
  deletion_policy = "DELETE"
}
```

> ⚠️ This is a **deliberate departure** from this module's secure default. Reserve `"DELETE"` for
> genuinely disposable, non-production endpoints — never a production endpoint any live association
> still references, given the cost and security-coverage implications of an accidental destroy.
</details>

<details><summary><strong>8 · <code>deletion_policy = "ABANDON"</code> opt-out</strong></summary>

```hcl
module "ngfw_endpoint_migrating" {
  source = "git::https://github.com/microsoftexpert/terraform-google-network-security-firewall-endpoint.git?ref=v1.0.0"

  name            = "casey-ngfw-endpoint-migrating-uc1a"
  location        = "us-central1-a"
  parent          = "projects/casey-prod-networking"
  deletion_policy = "ABANDON"
}
```

> ⚠️ `"ABANDON"` removes the resource from Terraform state without touching the live endpoint —
> useful when handing an endpoint off to manual/out-of-band management, but the (still billed)
> appliance keeps running, and any live association keeps functioning, after the state removal.
</details>

<details><summary><strong>9 · Endpoint with labels</strong></summary>

```hcl
module "ngfw_endpoint_labeled" {
  source = "git::https://github.com/microsoftexpert/terraform-google-network-security-firewall-endpoint.git?ref=v1.0.0"

  name     = "casey-ngfw-endpoint-labeled-uc1a"
  location = "us-central1-a"
  parent   = "projects/casey-prod-networking"

  labels = {
    environment = "prod"
    team        = "network-engineering"
    cost_center = "netsec"
  }
}
```

> ℹ️ `labels` is non-authoritative per the provider — this module only manages the labels present
> in its own configuration; see `effective_labels`/`terraform_labels` for the full merged view on
> the live resource. Given the Enterprise-tier cost of this resource, a `cost_center` label is a
> practical choice for chargeback reporting.
</details>

<details><summary><strong>10 · Custom create/update/delete timeouts</strong></summary>

```hcl
module "ngfw_endpoint_extended_timeout" {
  source = "git::https://github.com/microsoftexpert/terraform-google-network-security-firewall-endpoint.git?ref=v1.0.0"

  name     = "casey-ngfw-endpoint-slow-region-uc1a"
  location = "us-central1-a"
  parent   = "projects/casey-prod-networking"

  timeouts = {
    create = "90m"
    delete = "90m"
  }
}
```

> ℹ️ The provider's own default is already 60 minutes for each of create/update/delete on this
> resource — 3x the `address-group` sibling's 20-minute default. Extend further only if a specific
> zone's provisioning is known to reliably exceed 60 minutes.
</details>

<details><summary><strong>11 · Multiple endpoints across zones via root-module <code>for_each</code></strong></summary>

```hcl
locals {
  ngfw_endpoints_by_zone = toset(["us-central1-a", "us-central1-b", "us-east1-b"])
}

module "ngfw_endpoints" {
  source   = "git::https://github.com/microsoftexpert/terraform-google-network-security-firewall-endpoint.git?ref=v1.0.0"
  for_each = local.ngfw_endpoints_by_zone

  name     = "casey-ngfw-endpoint-${each.key}"
  location = each.key
  parent   = "projects/casey-prod-networking"
}
```

> 💰 Each zone in this `for_each` provisions its own independently billed Cloud NGFW
> Enterprise-tier appliance — cost scales linearly with zone count, not with traffic. This module
> itself has no internal `for_each` (it is standalone); a caller needing coverage across several
> zones wraps the module call in a `for_each` at the composition level, as shown here.
</details>

<details><summary><strong>12 · Consuming outputs diagnostically</strong></summary>

```hcl
module "ngfw_endpoint" {
  source = "git::https://github.com/microsoftexpert/terraform-google-network-security-firewall-endpoint.git?ref=v1.0.0"

  name     = "casey-ngfw-endpoint-uc1a"
  location = "us-central1-a"
  parent   = "projects/casey-prod-networking"
}

output "ngfw_endpoint_id" {
  value = module.ngfw_endpoint.id
}

output "ngfw_endpoint_self_link" {
  value = module.ngfw_endpoint.self_link
}

output "ngfw_endpoint_state" {
  value = module.ngfw_endpoint.state
}

output "ngfw_endpoint_associated_networks" {
  value       = module.ngfw_endpoint.associated_networks
  description = "Expected to be an empty list until a companion terraform-google-network-security-firewall-endpoint-association exists and its traffic routing is fully configured."
}
```

> ℹ️ `associated_networks` will read as `[]` immediately after this module's own apply — that is
> expected, not an error. See the mandatory end-to-end composition (Example 14) for what populates
> it.
</details>

<details><summary><strong>13 · Caller provider configuration for User ADC + <code>billing_project_id</code></strong></summary>

```hcl
# Root module provider block — NOT part of this module, shown here because the live provider
# doc's own warning applies directly to this resource:
#
# "If you are using User ADCs (Application Default Credentials) with this resource, you must
# specify a billing_project_id and set user_project_override to true in the provider
# configuration. Otherwise the ACM API will return a 403 error. Your account must have the
# serviceusage.services.use permission on the billing_project_id you defined."

provider "google" {
  user_project_override = true
  # project, region/zone, and credentials configured per our authentication model (ADC, WIF,
  # or a service-account key supplied out-of-band) — never a module variable.
}

module "ngfw_endpoint" {
  source = "git::https://github.com/microsoftexpert/terraform-google-network-security-firewall-endpoint.git?ref=v1.0.0"

  name               = "casey-ngfw-endpoint-uc1a"
  location           = "us-central1-a"
  parent             = "projects/casey-prod-networking"
  billing_project_id = "casey-prod-networking"
}
```

> ⚠️ Without both `user_project_override = true` on the provider block AND `billing_project_id` set
> on this module, a caller authenticating via User ADCs will see the ACM API return a 403 —
> documented here explicitly because it is the single most likely first-apply failure for this
> module (see 🔍 Troubleshooting).
</details>

<details><summary><strong>🏗️ 14 · End-to-end composition — endpoint + association + VPC network</strong></summary>

```hcl
module "project_services" {
  source = "git::https://github.com/microsoftexpert/terraform-google-project-services.git?ref=v1.0.0"

  # Enables networksecurity.googleapis.com and compute.googleapis.com for this composition.
}

module "vpc_network" {
  source = "git::https://github.com/microsoftexpert/terraform-google-vpc-network.git?ref=v1.0.0"

  network_name = "casey-inspected-workload-vpc"

  depends_on = [module.project_services]
}

module "ngfw_endpoint" {
  source = "git::https://github.com/microsoftexpert/terraform-google-network-security-firewall-endpoint.git?ref=v1.0.0"

  name               = "casey-ngfw-endpoint-uc1a"
  location           = "us-central1-a" # must match the association's own location, below
  parent             = "projects/casey-prod-networking"
  billing_project_id = "casey-prod-networking"

  depends_on = [module.project_services]
}

module "ngfw_endpoint_association" {
  source = "git::https://github.com/microsoftexpert/terraform-google-network-security-firewall-endpoint-association.git?ref=v1.0.0"

  name              = "casey-ngfw-association-uc1a"
  location          = "us-central1-a"                  # must match module.ngfw_endpoint's own zone
  firewall_endpoint = module.ngfw_endpoint.id          #.id, not.self_link — confirmed executable-example form
  network           = module.vpc_network.id            #.id, not.self_link — same confirmed-example reasoning
  parent            = "projects/casey-prod-networking" # project-only form on the association module

  depends_on = [module.ngfw_endpoint, module.vpc_network]
}
```

> 🏗️ This is the **complete, real, working activation path** for this module's current v1.0.0
> catalog position: the endpoint alone (this module) is inert until
> `terraform-google-network-security-firewall-endpoint-association` wires it to
> `module.vpc_network`'s `id` in the same zone. Both `firewall_endpoint` and `network` on the
> association consume `.id`, not `.self_link` — confirmed directly from that module's own live
> Example Usage block. `module.ngfw_endpoint.associated_networks` will remain `[]` until this
> association's own traffic routing is fully configured, and until then this reflects no billing
> difference — the endpoint bills as Enterprise-tier infrastructure regardless of whether an
> association exists yet.
</details>

---

## 📥 Inputs

| Variable | Type | Required | Default | Notes |
|---|---|---|---|---|
| `name` | `string` | Yes | — | Force-new |
| `location` | `string` | Yes | — | Force-new; a **zone** (e.g. `"us-central1-a"`), not a region |
| `parent` | `string` | Yes | — | `organizations/{id}` or `projects/{id}`; force-new; **required**, unlike the `address-group` sibling's optional `parent` |
| `billing_project_id` | `string` | No | `null` | Required for org scope; optional-but-must-match for project scope; not cross-validated at plan time |
| `endpoint_settings` | `object({ jumbo_frames_enabled })` | No | `null` | Single optional bool field |
| `deletion_policy` | `string` | No | `"PREVENT"` | Secure-by-default extension; `DELETE`/`ABANDON`/`PREVENT` |
| `labels` | `map(string)` | No | `{}` | GCP label-format validated |
| `timeouts` | `object({ create, update, delete })` | No | `null` | All three supported, **60m** provider default each |

<details><summary><strong>Full variable schemas</strong></summary>

```hcl
variable "name" {
  type = string
  # length(trimspace(var.name)) > 0 enforced via validation {}
}

variable "location" {
  type = string
  # length(trimspace(var.location)) > 0 enforced via validation {}
  # Required, no default — a zone (e.g. "us-central1-a"), not a region.
}

variable "parent" {
  type = string
  # can(regex("^(organizations|projects)/[^/]+$",...)) enforced via validation {}
  # Required — no default, unlike the address-group sibling's optional parent.
}

variable "billing_project_id" {
  type    = string
  default = null
}

variable "endpoint_settings" {
  type = object({
    jumbo_frames_enabled = optional(bool)
  })
  default = null
}

variable "deletion_policy" {
  type    = string
  default = "PREVENT"
  # contains(["DELETE", "ABANDON", "PREVENT"],...) enforced via validation {}
}

variable "labels" {
  type    = map(string)
  default = {}
  # GCP label key/value format enforced via validation {}
}

variable "timeouts" {
  type = object({
    create = optional(string)
    update = optional(string)
    delete = optional(string)
  })
  default = null
}
```

No `project` variable exists — `parent` is the sole, schema-justified scoping mechanism, and it is
**required** (this resource's own schema, unlike the `address-group` sibling's optional `parent`).
</details>

---

## 🧾 Outputs

| Output | Description |
|---|---|
| `id` | `{{parent}}/locations/{{location}}/firewallEndpoints/{{name}}` |
| `self_link` | Server-defined URL of this resource (confirmed present) |
| `name` | The firewall endpoint's name, as supplied |
| `state` | Current API-reported state (informational) |
| `associated_networks` | Networks associated in this zone; **empty until a companion association exists and its traffic routing is fully configured** |

---

## 🧠 Architecture Notes

- **`parent` is required, dual-form, and force-new.** Confirmed directly from the live doc's own
 two Example Usage blocks (`organizations/123456789` and `projects/my-project-name`). Unlike the
 `address-group` sibling's optional `parent`, there is no "infer from provider configuration"
 fallback for this resource.
- **`billing_project_id`'s conditional requirement is invisible to `validate`/`fmt`.** An
 organization-scoped endpoint missing `billing_project_id` plans cleanly and fails only at
 `apply` — this library's plan-only posture cannot catch this cross-field constraint.
- **Timeouts default to 60 minutes** — 3x the `address-group`/`security-profile` family's 20-minute
 defaults, reflecting a real, per-zone deployed appliance rather than an API-only object.
- **`self_link` is present**, a deliberate contrast with `address-group`, which has none — do not
 assume a blanket "no self_link" rule across every `network_security_*` sibling in this catalog.
- **`associated_networks` populates only after a companion association's routing is fully
 configured** — an empty list immediately after this module's own apply is expected, not an
 error.
- **`name`, `location`, and `parent` are all force-new** — each is part of the resource's own `id`.
 Changing any of them tears down the deployed inspection appliance.
- **`deletion_policy` defaults to `"PREVENT"`**, a documented extension (provider default
 is `"DELETE"`) — see 🧱 Design Principles.

---

## 🧱 Design Principles

| Concern | Secure default | Opt-out (explicit) |
|---|---|---|
| Deletion guard | `deletion_policy = "PREVENT"` — extension (provider default is `"DELETE"`) | Caller sets `"DELETE"` or `"ABANDON"` explicitly |
| **Cost tier (cost-safety, not a security control)** | **This resource incurs Cloud NGFW Enterprise-tier billing the instant it exists, regardless of traffic volume — no default makes this "free"; the empty call still produces billed infrastructure.** | Caller confirms Enterprise-tier Cloud Firewall is a deliberate, budgeted choice before applying; there is no opt-out short of not applying the module |
| Scoping ambiguity | `parent` required, no default — matches this resource's own schema (unlike the optional `address-group` form) | N/A — caller must supply an explicit `organizations/{id}` or `projects/{id}` |
| Location ambiguity | `location` required, no default | N/A — caller must supply an explicit zone |
| Resource labeling | `labels` validated against GCP's closed key/value format | N/A — malformed labels rejected at plan time |
| Project/org scoping | Only `parent` exposed (schema-justified, required); no generic `project` override invented | N/A — this resource's schema has no conflicting `project` argument |

---

## 🚀 Runbook

```powershell
cd terraform-google-network-security-firewall-endpoint
terraform init -backend=false
terraform validate
terraform fmt -check
```

Pin the module source to `?ref=v1.0.0` — never a branch. This library is plan-only from an
authoring session; a human applies from CI with valid Workload Identity Federation or ADC
credentials, having confirmed the cost-safety prerequisite above.

---

## 🧪 Testing

`terraform validate` confirms internal type/reference consistency — including the `name`/`location`
non-empty checks, the `parent` dual-form regex, the `deletion_policy` enum, and the label-format
validation — evaluated against the caller's actual variable values before any GCP API call.
`terraform fmt -check` confirms canonical formatting.

**Neither can confirm**: that Cloud NGFW Enterprise-tier is actually enabled/budgeted for the
target organization or project; that `billing_project_id`'s conditional requirement (mandatory for
org scope) has actually been satisfied; that IAM propagation for a freshly-granted
`roles/networksecurity.admin` has completed; or that the caller's `google` provider block correctly
sets `user_project_override = true` alongside `billing_project_id` when using User ADCs. Only a
real `terraform plan`/`apply` against a live project, with valid credentials and a provisioned
Enterprise-tier subscription, exercises any of these — and that step belongs to the consuming CI
pipeline, not this authoring session.

---

## 💬 Example Output

```
$ terraform output

id = "projects/casey-prod-networking/locations/us-central1-a/firewallEndpoints/casey-ngfw-endpoint-uc1a"
self_link = "https://networksecurity.googleapis.com/v1/projects/casey-prod-networking/locations/us-central1-a/firewallEndpoints/casey-ngfw-endpoint-uc1a"
name = "casey-ngfw-endpoint-uc1a"
state = "ACTIVE"
associated_networks = []
```

---

## 🔍 Troubleshooting

| Symptom | Cause | Fix |
|---|---|---|
| `apply` fails with a 403 from the ACM API | Using User ADC without `billing_project_id` + `user_project_override = true` set in the provider configuration | Set both per the live doc's warning, or switch to Workload Identity Federation per this suite's authentication-model convention |
| `apply` fails on an organization-scoped endpoint despite a clean `plan` | `billing_project_id` omitted — required for org scope, not enforceable at plan time | Set `billing_project_id` explicitly when `parent` is `organizations/{id}` |
| `apply` fails on a project-scoped endpoint with `billing_project_id` set | `billing_project_id` does not match the endpoint's own project | Either omit it (inferred to match) or set it to the identical project id |
| `Error: Invalid value for variable` referencing `parent` | `parent` set to a string not matching `organizations/{id}` or `projects/{id}` | Correct the format — this module has no default, unlike its `address-group` sibling |
| `associated_networks` reads as `[]` after a successful apply | Expected — no companion association exists yet, or its traffic routing is not yet fully configured | Apply a `terraform-google-network-security-firewall-endpoint-association` referencing this module's `id`; re-check after its routing completes |
| `destroy` fails or is refused | `deletion_policy = "PREVENT"` (the default) | Set `deletion_policy = "DELETE"` explicitly and re-`apply` before the subsequent `destroy` — this is a GCP API-enforced guard |
| Unexpectedly high Cloud Firewall billing | Cloud NGFW Enterprise-tier bills standing infrastructure regardless of traffic volume, including endpoints in `for_each` across multiple zones | Confirm the intended zone count against budget before applying; there is no lower-cost tier for this resource |
| Applying principal gets `PERMISSION_DENIED` creating/updating the endpoint | The Terraform service account/user lacks `roles/networksecurity.admin` (or an equivalent grant) | Grant `roles/networksecurity.admin` to the applying principal — see 🔑 Required IAM Roles for the confirmation-status caveat |

---

## 🔗 Related Docs

- [`google_network_security_firewall_endpoint` provider resource reference](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/network_security_firewall_endpoint)
- [Create and associate firewall endpoints (Google Cloud how-to guide)](https://cloud.google.com/firewall/docs/configure-firewall-endpoints)
- [Firewall endpoint overview](https://cloud.google.com/firewall/docs/about-firewall-endpoints)
- [Network Security IAM roles and permissions](https://cloud.google.com/iam/docs/roles-permissions/networksecurity)
- `terraform-google-network-security-firewall-endpoint-association` — mandatory companion that activates this endpoint against a network
- `terraform-google-vpc-network` — eventual, indirect consumer via the association module
- `terraform-google-project-services` — must enable `networksecurity.googleapis.com` before this module applies
- This module's [`SCOPE.md`](./SCOPE.md)
