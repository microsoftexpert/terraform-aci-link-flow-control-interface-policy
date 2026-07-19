# 💙 Cisco ACI **Link Flow Control Interface Policy** Terraform Module

> Manage a Cisco ACI **link flow control interface policy** — a fabric access policy (class `qosLlfcIfPol`, DN `uni/infra/llfc-{name}`) controlling IEEE 802.3x link-level (PAUSE frame) flow control, independently per direction — as a typed, secure-by-default building block targeting `CiscoDevNet/aci ~> 2.20`.

![Terraform](https://img.shields.io/badge/Terraform-%3E%3D1.3.0-7B42BC?logo=terraform&logoColor=white)
![Provider](https://img.shields.io/badge/CiscoDevNet%2Faci-~%3E%202.20-00BCEB?logo=cisco&logoColor=white)
![Module Version](https://img.shields.io/badge/module-v1.0.0-1F6FEB)
![Type](https://img.shields.io/badge/type-standalone-8957E5)
![Resources](https://img.shields.io/badge/resources-1-2E7D32)

## 🧩 Overview

This module manages a single ACI link flow control interface policy and its metadata tail as one coherent,
secure-by-default unit:

- 🚦 **The link flow control interface policy** (`aci_link_level_flow_control_interface_policy.this`) — a
  fabric access policy in the ACI Management Information Tree (MIT), addressed by the Distinguished Name
  `uni/infra/llfc-{name}`, that governs 802.3x link-level PAUSE-frame behavior on the leaf/spine interface it
  is eventually bound to.
- ↔️ **Independent receive/send direction control** — `receive_state` (honor received PAUSE frames) and
  `send_state` (transmit PAUSE frames), each a closed `off` / `on` enum.
- 🏷️ **The ACI metadata tail** — `annotation` (preserved as `orchestrator:terraform` so Terraform-managed
  objects are identifiable in APIC), `name_alias`, and `description`, plus `owner_key` / `owner_tag` and the
  `annotations` / `tags` key-value lists.
- 🔑 **Scope, not credentials** — the policy is a fabric-infra object created directly under `uni/infra` with
  no parent DN; authentication and the APIC URL are the caller's provider concern and are never module
  variables.

> 💡 **Why it matters:** link-level flow control is a coarse, non-differentiated pause mechanism — enabling
> it unnecessarily can propagate congestion across an entire interface rather than a single traffic class. A
> single, reviewable, versioned policy that defaults both directions to `off` keeps interface behavior
> predictable and auditable across the fabric's leaf/spine interface policy groups.

## ❤️ Support this project

If these Terraform modules have been helpful to you or your organization, I'd appreciate your support
in any of the following ways:

- ⭐ **Star this repository** to help others discover this Terraform module.
- 🤝 **Connect with me on LinkedIn:** [linkedin.com/in/microsoftexpert](https://www.linkedin.com/in/microsoftexpert)
- ☕ **Buy me a coffee:** [buymeacoffee.com/microsoftexpert](https://buymeacoffee.com/microsoftexpert)

Whether it's a star, a professional connection, or a coffee, every gesture helps keep these modules
actively maintained and continually improving. Thank you for being part of the community!

## 🗺️ Where this fits in the family

```mermaid
graph LR
  apic["Cisco APIC fabric (provider auth, out of band)"]:::ext
  lfc["terraform-aci-link-flow-control-interface-policy (this module)"]:::this
  qllfc["aci_link_level_flow_control_interface_policy - class qosLlfcIfPol - DN uni/infra/llfc-{name}"]:::keystone
  llp["terraform-aci-link-level-interface-policy"]:::sib
  pfc["terraform-aci-priority-flow-control-interface-policy"]:::sib
  l2["terraform-aci-l2-interface-policy"]:::sib
  lapg["terraform-aci-leaf-access-port-policy-group"]:::sib
  labpg["terraform-aci-leaf-access-bundle-policy-group"]:::sib
  sapg["terraform-aci-spine-access-port-policy-group"]:::sib

  apic -->|"provider configured by caller"| lfc
  lfc -->|"manages"| qllfc
  lfc -->|"policy id (DN)"| lapg
  lfc -->|"policy id (DN)"| labpg
  lfc -->|"policy id (DN)"| sapg
  llp -->|"policy id (DN)"| lapg
  pfc -->|"policy id (DN)"| lapg
  l2 -->|"policy id (DN)"| lapg

  classDef this fill:#00BCEB,color:#fff,stroke:#00BCEB;
  classDef keystone fill:#0D274D,color:#fff,stroke:#0D274D;
  classDef sib fill:#f5f5f5,color:#333,stroke:#cccccc;
  classDef ext fill:#eeeeff,color:#333,stroke:#9999ff;
```

The link flow control interface policy is a fabric-infra object created directly under `uni/infra` — it takes
no parent DN. It emits an `id` (its DN, `uni/infra/llfc-{name}`) that leaf/spine interface policy group
modules consume, alongside sibling interface policies (link-level, priority flow control, L2, and others),
when composing a switch's interface behavior.

## 🧬 What this module builds

```mermaid
graph TD
  n["link_flow_control_interface_policy.name (required, immutable)"]:::in
  states["receive_state / send_state (off | on, independent)"]:::in
  meta["annotation / name_alias / description / owner_key / owner_tag"]:::in
  at["annotations / tags (key/value maps)"]:::in
  this["aci_link_level_flow_control_interface_policy.this (keystone, qosLlfcIfPol)"]:::this
  oid["output: id (DN uni/infra/llfc-{name})"]:::out
  onm["output: name"]:::out

  n --> this
  states --> this
  meta --> this
  at --> this
  this --> oid
  this --> onm

  classDef this fill:#00BCEB,color:#fff,stroke:#00BCEB;
  classDef in fill:#f5f5f5,color:#333,stroke:#cccccc;
  classDef out fill:#eeeeff,color:#333,stroke:#9999ff;
```

**Resource inventory**

| Resource | Name | Cardinality | Role |
|---|---|---|---|
| `aci_link_level_flow_control_interface_policy` | `this` | 1 (keystone) | The link flow control interface / 802.3x pause access policy (`qosLlfcIfPol`). |

## ✅ Provider / Versions

| Requirement | Value |
|---|---|
| Terraform | `>= 1.3.0` (uses `optional()` object defaults) |
| Provider | `CiscoDevNet/aci ~> 2.20` |
| Provider block | **None in this module** — the caller configures and authenticates the provider (username/password, X.509 signature, or login domain) out of band. |
| Scope | None — the policy is created directly under the fabric's `uni/infra` container (no parent DN). |

**Schema notes that bite** (verified against the live provider schema):

- 🔒 **`link_flow_control_interface_policy.name` is immutable.** Changing it forces replacement — any
  interface policy group still referencing the old DN by relation must be reconciled.
- ℹ️ **The live schema behaves as a migrated (plugin-framework) resource**, even though the published
  provider documentation for `aci_link_level_flow_control_interface_policy` carries no explicit migration
  banner. `annotations` and `tags` are typed `{ key, value }` set attributes assigned with `=`, and an
  invalid `receive_state` / `send_state` value surfaces the plugin-framework validator message
  (`Attribute X value must be one of: [...]`) rather than the classic SDKv2 phrasing — the live schema is
  the ground truth this module was built against.
- ⚠️ **No `parent_dn` (or `tenant_dn`) argument exists on this resource at all.** Unlike tenant-scoped
  objects, `qosLlfcIfPol` is created directly under the fixed `uni/infra` container from `name` alone — this
  module intentionally exposes no parent DN variable.
- ℹ️ **`receive_state` and `send_state` are independent closed enums** (`off` / `on`), confirmed live
  against the provider — either direction can be enabled without the other.
- ⚠️ **Distinct from Priority Flow Control (PFC).** This policy governs legacy, non-differentiated 802.3x
  PAUSE frames; PFC (class `qosPfcIfPol`) pauses traffic per-802.1p-class and is generally preferred for
  lossless fabric/storage traffic. Do not conflate the two when composing an interface's QoS posture.
- ℹ️ **`annotation` (singular) and `annotations` (plural) are different fields.** `annotation` is the single
  orchestrator marker (defaults to `orchestrator:terraform`); `annotations` is the separate user-defined
  tagAnnotation list. This module manages both.
- ℹ️ **The policy has no effect on its own.** It only changes interface behavior once bound into a leaf/spine
  (or access/leaf-access-port/spine-access-port) interface policy group — a separate module's concern.

## 🔑 Required APIC Roles & Privileges

Scope the caller's APIC login to the least privilege this module needs:

- **Create / modify / delete the policy:** the `admin` role, or a custom role with **fabric-infra-policy**
  (access policy) **write** privilege scoped to the `all` (or an appropriately delegated infrastructure)
  security domain. Interface policies are fabric-wide access-policy objects, not tenant-scoped.
- **Reference from a policy group:** **read** on this policy for whichever role manages the leaf/spine
  interface policy groups that bind it.

The module never sees a credential — authentication is a provider/caller concern supplied out of band (e.g.
`ACI_USERNAME` / `ACI_PASSWORD`, or `ACI_PRIVATE_KEY` / `ACI_CERT_NAME` for signature-based auth).

## Cisco ACI Prerequisites

- A reachable Cisco APIC (`ACI_URL`) whose version is compatible with the `~> 2.20` provider, with the
  provider configured and authenticated by the caller.
- In production, the provider should be configured with `insecure = false` and proper CA trust — the
  provider's own default (`insecure = true`, skip TLS verification) is not a safe steady state.
- No parent object is required beyond the fabric's built-in `uni/infra` container, which always exists on a
  running APIC.
- To take effect on an interface, the policy's DN must be bound into a leaf/spine interface policy group —
  out of this module's scope, but a prerequisite for the policy to influence anything.

## 📁 Module Structure

```
terraform-aci-link-flow-control-interface-policy/
├── providers.tf     # terraform{} + required_providers (aci ~> 2.20); no provider block
├── variables.tf     # the link_flow_control_interface_policy object — deeply typed, secure defaults, heredoc schema, validations
├── main.tf          # aci_link_level_flow_control_interface_policy.this (keystone) + direction controls + metadata tail
├── outputs.tf       # id (the DN) first, then name
├── README.md        # this document
├── SCOPE.md         # cross-module contract (scope, consumes/emits, roles, prerequisites)
├── LICENSE          # MIT
└── .gitignore       # canonical library ignore set
```

## ⚙️ Quick Start

```hcl
# The caller configures the provider (authentication is out of band).
provider "aci" {
  # username / password, or private_key + cert_name for signature auth;
  # url = "https://apic.example.com"; set insecure = false in production.
}

module "link_flow_control_policy" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-link-flow-control-interface-policy.git?ref=v1.0.0"

  link_flow_control_interface_policy = {
    name = "leaf-default"
  }
}

output "link_flow_control_policy_dn" {
  value = module.link_flow_control_policy.id # pass to a leaf/spine interface policy group module
}
```

## 🔌 Cross-Module Contract

**Consumes**

| Input | Type | Typical source |
|---|---|---|
| `link_flow_control_interface_policy` | `object({...})` | caller (name + PAUSE-frame direction posture + metadata tail) |

**Emits**

| Output | Description | Consumed by |
|---|---|---|
| `id` | Link flow control interface policy DN (`uni/infra/llfc-{name}`) — primary reference | leaf/spine interface policy group modules (as the link-flow-control-policy relation) |
| `name` | Policy name | composition / audit |

## 📚 Example Library

<details><summary><strong>1 · Minimal — a link flow control policy with secure defaults</strong></summary>

```hcl
module "link_flow_control_policy" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-link-flow-control-interface-policy.git?ref=v1.0.0"

  link_flow_control_interface_policy = {
    name = "leaf-default"
  }
}
```

> 💡 The minimal call creates only the policy. Both `receive_state` and `send_state` stay `off`, and
> `annotation` is preserved as `orchestrator:terraform` — nothing enables link-level pause on an interface by
> default.
</details>

<details><summary><strong>2 · Description and GUI alias</strong></summary>

```hcl
module "link_flow_control_policy" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-link-flow-control-interface-policy.git?ref=v1.0.0"

  link_flow_control_interface_policy = {
    name        = "leaf-default"
    name_alias  = "Leaf Default Flow Control"
    description = "Default link flow control policy for standard leaf-facing interfaces"
  }
}
```

> ℹ️ `name_alias` is a display alias shown in the APIC GUI; `name` remains the immutable identity encoded in
> the DN.
</details>

<details><summary><strong>3 · A custom annotation marker</strong></summary>

```hcl
module "link_flow_control_policy" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-link-flow-control-interface-policy.git?ref=v1.0.0"

  link_flow_control_interface_policy = {
    name       = "leaf-default"
    annotation = "orchestrator:terraform:network-platform"
  }
}
```

> 🔒 Keep the `orchestrator:terraform` prefix so Terraform-managed objects stay identifiable in APIC. This
> suite defaults `annotation` to `orchestrator:terraform`; override it only to extend, not to erase, that
> marker.
</details>

<details><summary><strong>4 · User metadata via the annotations (tagAnnotation) list</strong></summary>

```hcl
module "link_flow_control_policy" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-link-flow-control-interface-policy.git?ref=v1.0.0"

  link_flow_control_interface_policy = {
    name = "leaf-default"
    annotations = {
      "cost-center" = "CC-4021"
      "environment" = "production"
      "owner"       = "network-platform"
    }
  }
}
```

> ℹ️ `annotations` is given as an ergonomic `{ key = value }` map and rendered as the ACI `tagAnnotation`
> `{key, value}` list. Keys are unique by construction.
</details>

<details><summary><strong>5 · Classification tags (tagTag) list</strong></summary>

```hcl
module "link_flow_control_policy" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-link-flow-control-interface-policy.git?ref=v1.0.0"

  link_flow_control_interface_policy = {
    name = "leaf-default"
    tags = {
      "tier" = "gold"
      "role" = "leaf-facing"
    }
  }
}
```

> ℹ️ `tags` maps to the ACI `tagTag` list — use it for classification/labeling distinct from the free-form
> `annotations`.
</details>

<details><summary><strong>6 · Ownership and correlation keys</strong></summary>

```hcl
module "link_flow_control_policy" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-link-flow-control-interface-policy.git?ref=v1.0.0"

  link_flow_control_interface_policy = {
    name      = "leaf-default"
    owner_key = "cmdb-9931"
    owner_tag = "provisioned-by-network-automation"
  }
}
```

> ℹ️ `owner_key` and `owner_tag` let external systems correlate this object with their own records — neither
> carries security posture.
</details>

<details><summary><strong>7 · Enabling receive-side pause only</strong></summary>

```hcl
module "link_flow_control_policy" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-link-flow-control-interface-policy.git?ref=v1.0.0"

  link_flow_control_interface_policy = {
    name          = "leaf-rx-pause"
    receive_state = "on"
  }
}
```

> ℹ️ Enabling `receive_state` alone lets the interface honor PAUSE frames sent by its peer without generating
> them itself — a common asymmetric posture toward a congestion-sensitive endpoint.
</details>

<details><summary><strong>8 · Enabling send-side pause only</strong></summary>

```hcl
module "link_flow_control_policy" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-link-flow-control-interface-policy.git?ref=v1.0.0"

  link_flow_control_interface_policy = {
    name       = "leaf-tx-pause"
    send_state = "on"
  }
}
```

> ⚠️ Enabling `send_state` lets this interface transmit PAUSE frames upstream when congested — verify the peer
> honors 802.3x pause before relying on this for congestion control.
</details>

<details><summary><strong>9 · Bidirectional flow control for a legacy storage-facing interface</strong></summary>

```hcl
module "link_flow_control_policy" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-link-flow-control-interface-policy.git?ref=v1.0.0"

  link_flow_control_interface_policy = {
    name          = "leaf-storage-pause"
    receive_state = "on"
    send_state    = "on"
  }
}
```

> ⚠️ Symmetric link-level pause is coarse — it pauses the entire link, not a single traffic class. Prefer
> Priority Flow Control (a separate `qosPfcIfPol` policy/module) for lossless storage traffic sharing a link
> with other classes.
</details>

<details><summary><strong>10 · A fully-annotated policy (all metadata)</strong></summary>

```hcl
module "link_flow_control_policy" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-link-flow-control-interface-policy.git?ref=v1.0.0"

  link_flow_control_interface_policy = {
    name          = "leaf-default"
    name_alias    = "Leaf Default Flow Control"
    description   = "Default link flow control policy"
    owner_key     = "cmdb-9931"
    owner_tag     = "network-automation"
    annotations   = { "cost-center" = "CC-4021", "environment" = "production" }
    tags          = { "tier" = "gold" }
    receive_state = "off"
    send_state    = "off"
  }
}
```

</details>

<details><summary><strong>11 · Least-privilege operating model (documentation variant)</strong></summary>

```hcl
# Configure the provider with a login scoped to fabric access-policy management only —
# not a full fabric-wide admin — for day-2 changes to interface policies.
provider "aci" {
  # username    = "svc-infra-policy-admin"  # a custom role with fabric-infra-policy write
  # private_key = var.apic_private_key       # signature auth avoids login-rate limits
  # cert_name   = "terraform-cert"
  # url         = "https://apic.example.com"
  # insecure    = false
}

module "link_flow_control_policy" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-link-flow-control-interface-policy.git?ref=v1.0.0"
  link_flow_control_interface_policy = { name = "leaf-default" }
}
```

> 🔒 Interface access policies are fabric-wide objects; scope the login to a role with
> fabric-infra-policy write privilege rather than a blanket `admin` login. Prefer signature-based (X.509)
> auth for automation to avoid APIC login-rate thresholds.
</details>

<details><summary><strong>12 · Many link flow control policies from one definition (caller-side for_each)</strong></summary>

```hcl
locals {
  link_flow_control_policies = {
    "leaf-default"       = { name = "leaf-default" }
    "leaf-rx-pause"      = { name = "leaf-rx-pause", receive_state = "on" }
    "leaf-storage-pause" = { name = "leaf-storage-pause", receive_state = "on", send_state = "on" }
  }
}

module "link_flow_control_policies" {
  source   = "git::https://github.com/microsoftexpert/terraform-aci-link-flow-control-interface-policy.git?ref=v1.0.0"
  for_each = local.link_flow_control_policies

  link_flow_control_interface_policy = each.value
}

output "link_flow_control_policy_dns" {
  value = { for k, m in module.link_flow_control_policies : k => m.id }
}
```

> 💡 Instantiate the module with `for_each` to manage a fleet of link flow control policies from a single,
> auditable map.
</details>

<details><summary><strong>13 · Reading outputs for downstream wiring</strong></summary>

```hcl
module "link_flow_control_policy" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-link-flow-control-interface-policy.git?ref=v1.0.0"
  link_flow_control_interface_policy = { name = "leaf-default" }
}

output "link_flow_control_policy_dn"   { value = module.link_flow_control_policy.id }   # uni/infra/llfc-leaf-default
output "link_flow_control_policy_name" { value = module.link_flow_control_policy.name }
```

</details>

<details><summary><strong>14 · Composed alongside a sibling link-level interface policy</strong></summary>

```hcl
module "link_level_policy" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-link-level-interface-policy.git?ref=v1.0.0"
  link_level_interface_policy = { name = "leaf-server-facing" }
}

module "link_flow_control_policy" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-link-flow-control-interface-policy.git?ref=v1.0.0"
  link_flow_control_interface_policy = { name = "leaf-server-facing-pause" }
}
```

> ℹ️ Physical-layer behavior (speed, FEC, auto-negotiation) and link-level flow control are independent
> policies bound into the same leaf/spine interface policy group — one module per concern keeps each small
> and reviewable.
</details>

<details><summary><strong>15 · 🏗️ End-to-end composition — tenant fabric context → link flow control policy → leaf access port policy group</strong></summary>

```hcl
provider "aci" {
  # configured + authenticated by the caller; insecure = false in production
}

# 1) The link flow control policy — reusable 802.3x pause posture for a class of interfaces.
module "link_flow_control_policy" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-link-flow-control-interface-policy.git?ref=v1.0.0"
  link_flow_control_interface_policy = {
    name = "leaf-storage-pause"
  }
}

# 2) A sibling link-level (physical-layer) interface policy, composed alongside it.
module "link_level_policy" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-link-level-interface-policy.git?ref=v1.0.0"
  link_level_interface_policy = { name = "leaf-storage-facing" }
}

# 3) A leaf access port policy group binding these interface policies. This module
#    consumes this policy's DN via its own relation inputs, per its SCOPE.md contract
#    (link-level and other interface-policy relations are already modeled there; add a
#    link-flow-control relation to that module when your policy-group version supports it).
module "leaf_access_port_policy_group" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-leaf-access-port-policy-group.git?ref=v1.0.0"

  leaf_access_port_policy_group = {
    name                           = "storage-facing-ppg"
    relation_to_fabric_hif_policy  = module.link_level_policy.id
  }
}

# 4) A leaf interface profile referencing the policy group against a physical port selector.
module "leaf_interface_profile" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-leaf-interface-profile.git?ref=v1.0.0"

  leaf_interface_profile = {
    name = "storage-facing-profile"
  }
  # Port selectors bound to module.leaf_access_port_policy_group.id are configured by that
  # module's own selector inputs, per its SCOPE.md contract.
}

output "link_flow_control_policy_dn" { value = module.link_flow_control_policy.id }
```

> 🏗️ One link flow control policy in; a reusable, versioned 802.3x pause posture out. The interface policy
> group module is the composition point where this policy joins its siblings (link-level, CDP, LLDP, LACP,
> priority flow control, …) before being applied to physical ports through an interface profile.
</details>

## 📥 Inputs

| Name | Type | Required | Default | Description |
|---|---|:--:|---|---|
| `link_flow_control_interface_policy` | `object({...})` | ✅ | — | The policy: `name` (required, immutable) plus the PAUSE-frame direction controls and the metadata tail. |

<details><summary><strong>Full input schema (from <code>variables.tf</code>)</strong></summary>

```hcl
variable "link_flow_control_interface_policy" {
  type = object({
    name          = string                                     # REQUIRED, immutable (force-new), 1-64 chars
    receive_state = optional(string, "off")                    # off | on
    send_state    = optional(string, "off")                    # off | on
    annotation    = optional(string, "orchestrator:terraform") # ACI annotation marker (kept identifiable)
    name_alias    = optional(string, null)                     # GUI display alias
    description   = optional(string, null)                     # free-form description
    owner_key     = optional(string, null)                     # client correlation key
    owner_tag     = optional(string, null)                     # client correlation tag
    annotations   = optional(map(string), {})                  # tagAnnotation {key,value} pairs as a {key = value} map
    tags          = optional(map(string), {})                  # tagTag {key,value} pairs as a {key = value} map
  })
  # validation: name is 1-64 chars and matches ^[a-zA-Z0-9_.:-]+$ (ACI naming rules);
  # receive_state and send_state each validated against the live provider schema (off | on)
}
```

</details>

## 🧾 Outputs

| Output | Description | Notes |
|---|---|---|
| `id` | Link flow control interface policy Distinguished Name (`uni/infra/llfc-{name}`) | Primary cross-module reference — pass to a leaf/spine interface policy group's link-flow-control-policy relation. |
| `name` | Policy name | For composition / audit. |

## 🧠 Architecture Notes

- **One keystone, no children.** `aci_link_level_flow_control_interface_policy.this` is the single resource.
  The policy is a reusable PAUSE-frame posture; the object that actually applies it to an interface (a
  leaf/spine interface policy group) is owned by its own module and references this policy by DN — keeping
  this module small and composable.
- **No parent DN by design.** Unlike tenant-scoped objects, `qosLlfcIfPol` lives directly under the fabric's
  fixed `uni/infra` container and exposes no `parent_dn`/`tenant_dn` argument at all — this module correctly
  takes no parent variable, unlike composite modules that wire a `tenant_dn` into their keystone.
- **Live schema over doc snapshot.** The published provider docs for this resource carry no migration
  banner, but the live `~> 2.20` schema's typed nested attributes and validator error shape confirm
  plugin-framework behavior; this module was built against that live schema, per this suite's
  live-schema-wins convention.
- **Unmanaged when empty.** When `annotations` / `tags` are empty the module passes `null` rather than an
  empty list, so it never fights provider-computed state or produces a spurious diff.
- **Immutable identity.** `link_flow_control_interface_policy.name` is force-new: a rename destroys and
  recreates the policy. The two name `validation` blocks reject names that violate the ACI length/character
  rules at plan time, not apply time.
- **Secure by omission.** The minimal call preserves the `orchestrator:terraform` annotation and leaves both
  `receive_state` and `send_state` at `off` — nothing enables link-level pause by default.

## 🧱 Design Principles

| Concern | Secure default | How to opt out (deliberately) |
|---|---|---|
| `link_flow_control_interface_policy.annotation` | `orchestrator:terraform` — Terraform-managed objects stay identifiable in APIC | Extend the marker (e.g. add a team suffix); do not blank it. |
| `receive_state` | `off` — the interface does not honor received PAUSE frames | Set `on` only where the peer is a known, congestion-sensitive endpoint. |
| `send_state` | `off` — the interface does not transmit PAUSE frames | Set `on` only where the upstream peer is verified to honor 802.3x pause. |
| `annotations` / `tags` | `{}` — no user metadata managed, no spurious diffs | Populate the maps explicitly. |
| Transport (provider) | This suite instructs callers to set `insecure = false` with CA trust | The provider default is `insecure = true`; do not keep it as a steady state. |
| Secrets | None accepted or emitted | n/a — the policy carries no secret material; credentials are provider config. |

## 🚀 Runbook

```bash
# From the module directory (offline, no credentials, no backend):
terraform init -backend=false
terraform validate
terraform fmt -check
```

- Pin the module by immutable tag: `?ref=v1.0.0` — never a branch.
- This module is plan-only from the library's perspective. A human runs `terraform plan` / `apply` against a
  sub-production APIC from their own pipeline, with a login scoped to the permissions above. No cloud apply
  happens here.

## 🧪 Testing

The offline proof gate for this module:

- ✅ `terraform validate` — parses the module, resolves the `link_flow_control_interface_policy` object
  type, runs every `name`/enum validation, and confirms every argument exists in the provider schema.
- ✅ `terraform fmt -check` — canonical formatting.
- ⛔ **Not exercised offline** (only a real `plan` / `apply` against an APIC covers these): whether enabling
  `receive_state` / `send_state` produces the intended congestion behavior on the installed transceiver/NIC,
  APIC-side name-collision checks, and the computed DN returned as `id`.

## 💬 Example Output

```text
$ terraform output
id   = "uni/infra/llfc-leaf-default"
name = "leaf-default"
```

## 🔍 Troubleshooting

| Symptom | Cause | Fix |
|---|---|---|
| `link_flow_control_interface_policy.name must be 1-64 characters` | Name is empty or too long | Use a 1-64 character name. |
| `link_flow_control_interface_policy.name may contain only letters, digits, and the characters _ . : -` | Name has spaces or unsupported characters | Remove spaces/special characters (ACI naming rules). |
| `link_flow_control_interface_policy.receive_state must be one of: off, on` | An unsupported value was passed | Use `off` or `on`. |
| `link_flow_control_interface_policy.send_state must be one of: off, on` | An unsupported value was passed | Use `off` or `on`. |
| Changing `name` wants to destroy/recreate the policy | `name` is immutable (force-new) | Treat a rename as a migration; reconcile any interface policy group still referencing the old DN. |
| Policy exists but interface pause behavior is unchanged | The policy is not yet bound into an interface policy group | Reference this policy's `id` from the leaf/spine interface policy group module. |
| Interface still drops frames under congestion despite `send_state = "on"` | The peer does not honor 802.3x PAUSE, or Priority Flow Control is what the traffic class actually needs | Verify peer support; consider a dedicated Priority Flow Control (`qosPfcIfPol`) policy instead. |
| `Post ... 401` / authentication error | Provider not configured or wrong credentials | Configure the `aci` provider with valid credentials and `url`; prefer signature auth for automation. |
| TLS verification error against the APIC | `insecure = false` (correct) but no CA trust | Install the APIC's CA chain in the caller's trust store rather than reverting to `insecure = true`. |

## 🔗 Related Docs

- Cisco ACI provider — [`aci_link_level_flow_control_interface_policy`](https://registry.terraform.io/providers/CiscoDevNet/aci/latest/docs/resources/link_level_flow_control_interface_policy)
- Cisco ACI provider — [provider configuration & authentication](https://registry.terraform.io/providers/CiscoDevNet/aci/latest/docs)
- Cisco APIC object model — class `qosLlfcIfPol` (the link level flow control interface access policy).
- Sibling modules: `terraform-aci-link-level-interface-policy`, `terraform-aci-priority-flow-control-interface-policy`,
  `terraform-aci-l2-interface-policy`, `terraform-aci-leaf-access-port-policy-group`,
  `terraform-aci-leaf-access-bundle-policy-group`, `terraform-aci-spine-access-port-policy-group`,
  `terraform-aci-leaf-interface-profile`.
- This module's `SCOPE.md` — the cross-module contract.

---

> 💙 *"Infrastructure as Code should be standardized, consistent, and secure."*
