vim.filetype.add({
  extension = {
    -- Ansible and other Jinja templates
    j2 = "jinja",
    -- Neovim reads *.tf as "tf" (TinyFugue) when the file starts with a
    -- comment; here it's always Terraform. *.tfvars already maps to
    -- terraform-vars.
    tf = "terraform",
  },
})
