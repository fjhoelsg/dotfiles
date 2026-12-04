# dotfiles

Ansible-managed setup for macOS and Linux.

```sh
./bootstrap.sh                 # install Ansible if needed, then apply
./bootstrap.sh --check --diff  # preview changes without applying
./bootstrap.sh --tags rex      # apply only one tool
```

Edit files in this repo, then apply. Files in `~` are overwritten on apply,
so don't edit them directly.

Roles: `shell`, `ssh`, `git`, `rex`, `macos` (more coming: packages, zsh,
neovim).
