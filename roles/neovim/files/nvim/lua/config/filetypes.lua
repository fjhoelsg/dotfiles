-- Ansible YAML: role task, handler, default, var and meta files, and
-- playbooks. ansiblels attaches to yaml.ansible; treesitter highlights
-- it with the yaml parser (Neovim falls back to the first part of a
-- dotted filetype).
local ansible = {
  ["site%.ya?ml"] = "yaml.ansible",
  ["playbook.*%.ya?ml"] = "yaml.ansible",
  [".*/playbooks/[^/]+%.ya?ml"] = "yaml.ansible",
}
for _, dir in ipairs({ "tasks", "handlers", "defaults", "vars", "meta" }) do
  ansible[".*/roles/[^/]+/" .. dir .. "/.+%.ya?ml"] = "yaml.ansible"
end

vim.filetype.add({
  extension = {
    -- Ansible and other Jinja templates
    j2 = "jinja",
    -- Neovim reads *.tf as "tf" (TinyFugue) when the file starts with a
    -- comment; here it's always Terraform. *.tfvars already maps to
    -- terraform-vars.
    tf = "terraform",
  },
  pattern = ansible,
})
