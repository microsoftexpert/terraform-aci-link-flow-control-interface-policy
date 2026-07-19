# ── Keystone: the link flow control interface policy ─────────────────────────
# The link flow control interface policy (qosLlfcIfPol) is a fabric access policy
# created directly under the fixed uni/infra container; its id is the
# Distinguished Name uni/infra/llfc-{name}. It takes no parent DN — unlike
# tenant-scoped objects, qosLlfcIfPol has no separate parent module to compose
# under. `name` is immutable — a change forces a new policy. The policy governs
# 802.3x link-level (PAUSE frame) flow control and is applied to interfaces
# indirectly, by reference from a leaf/spine interface policy group.
resource "aci_link_level_flow_control_interface_policy" "this" {
  name = var.link_flow_control_interface_policy.name

  # 802.3x PAUSE-frame handling, independently per direction.
  receive_state = var.link_flow_control_interface_policy.receive_state
  send_state    = var.link_flow_control_interface_policy.send_state

  # Metadata tail.
  annotation  = var.link_flow_control_interface_policy.annotation
  name_alias  = var.link_flow_control_interface_policy.name_alias
  description = var.link_flow_control_interface_policy.description
  owner_key   = var.link_flow_control_interface_policy.owner_key
  owner_tag   = var.link_flow_control_interface_policy.owner_tag

  # ACI metadata lists (tagAnnotation / tagTag). Accepted as {key = value} maps for
  # ergonomics and converted to the provider's {key, value} object shape. Left
  # unmanaged (null) when empty so the module never fights provider-computed state.
  annotations = length(var.link_flow_control_interface_policy.annotations) > 0 ? [
    for k, v in var.link_flow_control_interface_policy.annotations : { key = k, value = v }
  ] : null
  tags = length(var.link_flow_control_interface_policy.tags) > 0 ? [
    for k, v in var.link_flow_control_interface_policy.tags : { key = k, value = v }
  ] : null
}
