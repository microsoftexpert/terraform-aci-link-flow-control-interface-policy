variable "link_flow_control_interface_policy" {
  description = <<-EOT
    The ACI link flow control interface policy to manage (resource
    aci_link_level_flow_control_interface_policy, class qosLlfcIfPol, DN
    uni/infra/llfc-{name}).

    A link flow control interface policy is a fabric access policy that controls
    IEEE 802.3x link-level (PAUSE frame) flow control on a leaf/spine interface —
    independently in the receive and send directions — before it is attached to
    a switch/interface via a policy group. It is created directly under the
    fabric's `uni/infra` container, so this module takes no parent DN. The
    minimal call (only `name`) produces the provider's safe, non-intrusive
    default posture: both receive and send PAUSE-frame handling `off`, matching
    most modern fabrics where congestion is managed by QoS/PFC rather than
    link-level pause — nothing that would silently throttle an interface already
    in production.

    object({
      name          = string                                     # REQUIRED. Policy name; immutable — a change forces replacement. 1-64 chars.
      receive_state = optional(string, "off")                     # off | on. Whether the interface honors received 802.3x PAUSE frames. Off by default.
      send_state    = optional(string, "off")                     # off | on. Whether the interface transmits 802.3x PAUSE frames. Off by default.
      annotation    = optional(string, "orchestrator:terraform")  # ACI annotation marker; preserved so Terraform-managed objects are identifiable in APIC.
      name_alias    = optional(string, null)                      # Display alias shown in the APIC GUI.
      description   = optional(string, null)                      # Free-form description.
      owner_key     = optional(string, null)                      # Client key for entity correlation.
      owner_tag     = optional(string, null)                      # Client tag (e.g. who/what created the object).
      annotations   = optional(map(string), {})                   # ACI tagAnnotation {key,value} pairs, given as a {key = value} map. Empty manages none.
      tags          = optional(map(string), {})                   # ACI tagTag {key,value} pairs, given as a {key = value} map. Empty manages none.
    })
  EOT

  type = object({
    name          = string
    receive_state = optional(string, "off")
    send_state    = optional(string, "off")
    annotation    = optional(string, "orchestrator:terraform")
    name_alias    = optional(string, null)
    description   = optional(string, null)
    owner_key     = optional(string, null)
    owner_tag     = optional(string, null)
    annotations   = optional(map(string), {})
    tags          = optional(map(string), {})
  })

  validation {
    condition     = length(var.link_flow_control_interface_policy.name) >= 1 && length(var.link_flow_control_interface_policy.name) <= 64
    error_message = "link_flow_control_interface_policy.name must be 1-64 characters (the ACI managed-object name limit)."
  }

  validation {
    condition     = can(regex("^[a-zA-Z0-9_.:-]+$", var.link_flow_control_interface_policy.name))
    error_message = "link_flow_control_interface_policy.name may contain only letters, digits, and the characters _ . : - (ACI naming rules; no spaces)."
  }

  validation {
    condition     = contains(["off", "on"], var.link_flow_control_interface_policy.receive_state)
    error_message = "link_flow_control_interface_policy.receive_state must be one of: off, on."
  }

  validation {
    condition     = contains(["off", "on"], var.link_flow_control_interface_policy.send_state)
    error_message = "link_flow_control_interface_policy.send_state must be one of: off, on."
  }
}
