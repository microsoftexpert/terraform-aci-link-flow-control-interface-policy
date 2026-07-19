output "id" {
  description = <<-EOT
    Distinguished Name (DN) of the link flow control interface policy —
    uni/infra/llfc-{name}. This is the primary cross-module reference: pass it
    as the link-flow-control-policy relation input to a leaf/spine interface
    policy group module, once that module models such a relation.
  EOT
  value       = aci_link_level_flow_control_interface_policy.this.id
}

output "name" {
  description = "The link flow control interface policy name (qosLlfcIfPol.name)."
  value       = aci_link_level_flow_control_interface_policy.this.name
}
