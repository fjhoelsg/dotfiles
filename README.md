# dotfiles

Ansible-managed setup for macOS and Arch Linux (including Omarchy).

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
- `git`: git config, global ignore and attributes, commit signing
- `macos`: macOS system settings (macOS only). The firewall step asks
  before using sudo; its tag is `macos-sudo`.
- `mise`: installs mise (its own installer, for `self-update`), its
  global config and global tools (latest kubectl, oc, Python, Terraform)
- `packages`: CLI tools (Homebrew on macOS, pacman on Arch). On macOS
  it also offers to install apps (AeroSpace, 1Password, Rancher Desktop,
  JetBrains Mono Nerd Font) and asks first.
- `rex`: Rex terminal config
- `shell`: `~/.hushlogin`
- `ssh`: SSH config, 1Password agent when running
- `zsh`: zsh and login environment (`~/.profile`, `~/.zshenv`,
  `~/.config/zsh/.zshrc`)

Coming: neovim.

## Set up by hand

- [Rex](https://www.superlogical.com/rex): terminal, not installable
  with Homebrew. Pick "JetBrainsMono Nerd Font" in its settings
  (Cmd+,); eza and starship need a Nerd Font for their icons.
- On Arch, 1Password and Rancher Desktop come from the AUR and aren't
  installed here.
- 1Password is optional: SSH and commit signing fall back to plain
  SSH keys without it.
