# dotfiles

Ansible-managed setup for macOS and Linux.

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
- `rex`: Rex terminal config
- `shell`: `~/.hushlogin`
- `ssh`: SSH config, 1Password agent when running
- `zsh`: zsh and login environment (`~/.profile`, `~/.zshenv`,
  `~/.config/zsh/.zshrc`)

Coming: packages, neovim.

## Apps not installed here

Used by these dotfiles if present, but installed by hand.

- 1Password: SSH agent and commit signing (optional, falls back to
  plain SSH keys)
- [Rex](https://www.superlogical.com/rex): terminal
