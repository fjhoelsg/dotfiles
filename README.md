# dotfiles

Ansible-managed setup for macOS.

```sh
./bootstrap.sh                         # install Ansible if needed, then apply
./bootstrap.sh --check --diff          # preview changes without applying
./bootstrap.sh --tags rex              # apply only one role
./bootstrap.sh --tags git,ssh          # apply several roles
./bootstrap.sh --skip-tags macos-sudo  # apply all, skip the sudo step
```

Edit files in this repo, then apply. Files in `~` are overwritten on apply,
so don't edit them directly.

## Roles

Each role has a tag with the same name, used with `--tags` and
`--skip-tags`.

- `cleanup`: runs after every apply; lists old files the roles moved
  aside (`*.bak-<timestamp>` in `~` and `~/.config`) and asks whether to
  delete them
- `git`: git config, global ignore and attributes
- `macos`: macOS system settings (macOS only). The firewall step asks
  before using sudo; its tag is `macos-sudo`.
- `mise`: installs mise (its own installer, for `self-update`), its
  global config and global tools (latest kubectl, oc, Python, Terraform)
- `packages`: CLI tools with Homebrew. It also offers to install apps
  (AeroSpace, 1Password, JetBrains Mono Nerd Font) and
  AI coding tools (Claude Code, Codex, T3 Code), asking first for each
  group.
- `rex`: Rex terminal config
- `shell`: `~/.hushlogin`
- `ssh`: SSH config. If this Mac has no Secure Enclave SSH key
  (`ssh_enclave_label`), asks before creating one, then writes its stub
  to `~/.ssh/id_ecdsa_sk` and prints the public key to add to GitHub.
- `zsh`: zsh and login environment (`~/.profile`, `~/.zshenv`,
  `~/.config/zsh/.zshrc`)

Coming: neovim.

## Set up by hand

- [Rex](https://www.superlogical.com/rex): terminal, not installable
  with Homebrew. The rex role sets its font (`rex_font`) and reloads
  `init.lua` on every run (quitting Rex keeps its server running with the
  old config).
- Container runtime: OrbStack (personal) or Rancher Desktop (work), with
  `brew install --cask orbstack` or `rancher`. Each ships its own `docker`
  CLI; `k3d` comes from the packages role.
- Removing a Secure Enclave SSH key: find its hex hash with
  `sc_auth list-ctk-identities` (not `-t ssh`, whose SHA256 hash
  `delete-ctk-identity` rejects), run `sc_auth delete-ctk-identity -h
  <hash>`, delete `~/.ssh/id_ecdsa_sk*` and remove the key from GitHub.
