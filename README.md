# dotfiles

```sh
git clone https://github.com/fjhoelsg/dotfiles.git
dotfiles/bootstrap.sh
```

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

On a fresh Mac, clone over HTTPS as above (there's no SSH key yet); the
first `git` asks to install the Command Line Tools. `bootstrap.sh` works
from any folder and installs Homebrew and Ansible if they're missing.
Once the ssh role has created the key and you've added
`~/.ssh/id_ecdsa_sk.pub` to GitHub (`gh auth login` can do that, see
below), switch the remote to SSH.

## Prompts

Nothing per machine is stored in the repo; a run asks instead. The
questions all come at the start, so the rest of the run needs no input
apart from the cleanup question at the end. Enter keeps the default shown in brackets,
and every y/N defaults to no. `--tags` asks only the questions of the
roles it runs. Each question rings the terminal bell and starts with a
bold `>> Input needed:` line.

- Apps and AI coding tools, only when one is missing
- Container runtime, only when none is installed
- Creating a Secure Enclave SSH key, only when this Mac has none
- Git name and email, every run
- Restarting Rex, only when its font changes and it's running
- Settings that need sudo, every run (skip with `--skip-tags macos-sudo`);
  after a yes, the sudo password, only when a setting isn't applied yet
- Deleting old files the roles moved aside, at the end, only when there
  are some
- Signing in to GitHub CLI, after the playbook, only when signed out

## Roles

Each role has a tag with the same name, used with `--tags` and
`--skip-tags`.

- `cleanup`: runs after every apply; lists old files the roles moved
  aside (`*.bak-<timestamp>` in `~` and `~/.config`) and asks whether to
  delete them
- `git`: git config, global ignore and attributes in `~/.config/git`.
  delta is the pager (Catppuccin Mocha on a dark background, Latte on a
  light one), and Neovim the diff and merge tool (`git difftool -d`,
  `git mergetool`).
  Name and email default to the current global config, else the macOS
  account's full name and the GitHub noreply address of this repo's
  owner.
- `macos`: macOS system settings, Caps Lock as Esc on every keyboard
  (also set again at login by a LaunchAgent). The sudo step turns on the
  firewall, sets display sleep and enables Touch ID for sudo (also inside
  Rex, with `pam_reattach`); its tag is `macos-sudo`.
- `mise`: installs mise (its own installer, so it can update itself), its
  global config and global tools (latest Go, kubectl, oc, Python, Rust,
  Terraform). `update` updates mise and the global tools.
- `neovim`: Neovim config in `~/.config/nvim` (an old one is moved
  aside) with its plugins (vim.pack) and treesitter parsers, all
  installed during the apply. Language servers, completion (blink.cmp),
  formatting (conform.nvim, on save only for Go, Rust, Terraform and
  projects with a StyLua, prettier or ruff config) and linters
  (nvim-lint); the servers and tools come from the packages role.
  `update` updates plugins and parsers; the plugin lockfile
  (`nvim-pack-lock.json`) stays on the machine.
- `packages`: CLI tools with Homebrew. It also offers to install apps
  (AeroSpace, 1Password and its CLI, JetBrains Mono Nerd Font) and
  AI coding tools (Claude Code, Codex, T3 Code), asking first for each
  group. If no container runtime is installed, asks which one to
  install: `none` (default), `orbstack` or `rancher` (Rancher Desktop).
  Each ships its own `docker` CLI; `k3d` is in the CLI tools. Casks
  from third-party taps (AeroSpace) are trusted one by one with
  `brew trust --cask`, not the whole tap.
- `rex`: Rex terminal `init.lua` (tmux-style bindings, prefix Ctrl+B;
  resize mode: Ctrl+B r, then h/j/k/l, Escape or Enter to leave; copy
  mode: Ctrl+B [, h/j/k/l to move, v to select, y to yank; Ctrl+B ] to
  paste) and font (`rex_font`). Reloads the config on every run (quitting
  Rex keeps its server running with the old config).
- `shell`: `~/.hushlogin` and the `update` command, which updates
  Homebrew, Neovim plugins and parsers, mise and its global tools, and
  the IBM Cloud CLI and plugins when installed.
- `ssh`: SSH config; machine-local hosts go in `~/.ssh/config.d/`. If
  this Mac has no Secure Enclave SSH key (`ssh_enclave_label`), asks
  before creating one, then writes its stub to `~/.ssh/id_ecdsa_sk`
  (public key in `id_ecdsa_sk.pub`).
- `zsh`: zsh and login environment (`~/.profile`, `~/.zshenv`,
  `~/.config/zsh/.zshrc`). History lives in `~/.local/state/zsh/history`;
  an old `~/.zsh_history` or `~/.zhistory` is merged into it once, then
  moved aside.


## Manual steps

Anything that needs a manual step shows up in the Reminders box at the
end of the run.

## Removing the SSH key

The ssh role never deletes Secure Enclave keys. To remove one, use the
hex hash from plain `sc_auth list-ctk-identities` (`-t ssh` shows a
SHA256 hash that `delete-ctk-identity` rejects):

```sh
sc_auth list-ctk-identities
sc_auth delete-ctk-identity -h <hash>
rm ~/.ssh/id_ecdsa_sk ~/.ssh/id_ecdsa_sk.pub
```

Then remove the public key wherever you added it.

## GitHub CLI sign-in

When `gh` is signed out, `bootstrap.sh` offers to run `gh auth login`
after the playbook. If you pick SSH for git, `gh` offers to upload any
`~/.ssh/*.pub`, including `id_ecdsa_sk.pub`; pick Skip if the key is
already there.

## Lint

Pull requests run yamllint (80 columns, `.yamllint`), ansible-lint,
shellcheck and StyLua (the Neovim config). Locally:

```sh
yamllint --strict . && ansible-lint \
  && shellcheck bootstrap.sh roles/shell/files/update \
  && stylua --check roles/neovim/files
```
