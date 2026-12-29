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

On a fresh Mac, clone over HTTPS (there's no SSH key yet). `bootstrap.sh`
installs Homebrew and Ansible if they're missing. Once the ssh role has
created the key and you've added `~/.ssh/id_ecdsa_sk.pub` to GitHub
(`gh auth login` can do that, see below), switch the remote to SSH.

## Prompts

Nothing per machine is stored in the repo; a run asks instead. Enter
keeps the default shown in brackets, and every y/N defaults to no.

- Git name and email, every run
- Apps and AI coding tools, only when one is missing
- Creating a Secure Enclave SSH key, only when this Mac has none
- Settings that need sudo, every run (skip with `--skip-tags macos-sudo`)
- Restarting Rex, only when its font changes and it's running
- Signing in to GitHub CLI, after the playbook, only when signed out
- Deleting old files the roles moved aside, only when there are some

## Roles

Each role has a tag with the same name, used with `--tags` and
`--skip-tags`.

- `cleanup`: runs after every apply; lists old files the roles moved
  aside (`*.bak-<timestamp>` in `~` and `~/.config`) and asks whether to
  delete them
- `git`: git config, global ignore and attributes in `~/.config/git`.
  Name and email default to the current global config, else the macOS
  account's full name and the GitHub noreply address of this repo's
  owner.
- `macos`: macOS system settings, Caps Lock as Esc on every keyboard
  (also set again at login by a LaunchAgent). The sudo step turns on the
  firewall, sets display sleep and enables Touch ID for sudo (also inside
  Rex, with `pam_reattach`); its tag is `macos-sudo`.
- `mise`: installs mise (its own installer, so it can update itself), its
  global config and global tools (latest kubectl, oc, Python, Terraform).
  mise updates itself automatically; `brew upgrade` also upgrades the
  global tools.
- `packages`: CLI tools with Homebrew. It also offers to install apps
  (AeroSpace, 1Password and its CLI, JetBrains Mono Nerd Font) and
  AI coding tools (Claude Code, Codex, T3 Code), asking first for each
  group. Casks from third-party taps (AeroSpace) are trusted one by one
  with `brew trust --cask`, not the whole tap.
- `rex`: Rex terminal `init.lua` and font (`rex_font`). Reloads the
  config on every run (quitting Rex keeps its server running with the
  old config).
- `shell`: `~/.hushlogin`
- `ssh`: SSH config; machine-local hosts go in `~/.ssh/config.d/`. If
  this Mac has no Secure Enclave SSH key (`ssh_enclave_label`), asks
  before creating one, then writes its stub to `~/.ssh/id_ecdsa_sk`
  (public key in `id_ecdsa_sk.pub`).
- `zsh`: zsh and login environment (`~/.profile`, `~/.zshenv`,
  `~/.config/zsh/.zshrc`)

Coming: neovim.

## Set up by hand

- [Rex](https://www.superlogical.com/rex): terminal, not installable
  with Homebrew.
- Container runtime, your pick: OrbStack or Rancher Desktop, with
  `brew install --cask orbstack` or `rancher`. Each ships its own `docker`
  CLI; `k3d` comes from the packages role.
- Lock screen right away: System Settings > Lock Screen > Require
  password after screen saver begins or display is turned off >
  Immediately.
- Key repeat changes need a log out and back in.
- Removing a Secure Enclave SSH key: find its hex hash with
  `sc_auth list-ctk-identities` (not `-t ssh`, whose SHA256 hash
  `delete-ctk-identity` rejects), run `sc_auth delete-ctk-identity -h
  <hash>`, delete `~/.ssh/id_ecdsa_sk*` and remove the public key
  wherever you added it.

## GitHub CLI sign-in

When `gh` is signed out, `bootstrap.sh` offers to run `gh auth login`
after the playbook; `gh` then asks for the host and protocol itself.

`gh` API calls always use the token from `gh auth login`. git clone and
push use the protocol chosen at sign-in, set per host, so hosts can
differ:

```sh
gh auth login -h github.com -p ssh      # git over SSH
gh auth login -h <ghe-host> -p https    # HTTPS, gh as git credential helper
```

With `-p ssh`, `gh` offers to upload any `~/.ssh/*.pub`, including
`id_ecdsa_sk.pub`; pick Skip if the key is already on GitHub. With
`-p https` no SSH key is needed. Change a host later with
`gh config set git_protocol ssh -h github.com`.

## Lint

Pull requests run yamllint (80 columns, `.yamllint`), ansible-lint and
shellcheck. Locally:

```sh
yamllint --strict . && ansible-lint && shellcheck bootstrap.sh
```
