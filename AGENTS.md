# AGENTS.md

Ansible playbook that sets up macOS machines. `bootstrap.sh` installs
Homebrew and Ansible, runs `site.yml`, then offers `gh auth login`.
README.md is the user-facing doc: read it for what each role does and the
current list of prompts.

## Layout

- `site.yml`: the role list, each with a tag of the same name, and the
  shared `config_home` var (XDG). `cleanup` runs last, tagged `always`.
- `roles/<tool>/`: `defaults/`, `tasks/` (`ask.yml` for its prompts),
  `files/`, `templates/`, `handlers/` as needed. Role variables carry the
  role name as prefix (`git_name`, `packages_brew`).
- `roles/common/`: shared task files called with `include_role` and
  `tasks_from`; not in `site.yml`. Use `move_aside` to rename files a role
  replaces.
  Use `remind` for anything the user must do by hand: reminders are
  printed together at the end of the run, not with `debug` mid-run.
  Anything that needs manual intervention gets a reminder: an app's
  sign-in, permission or first launch, or a tool that can't be installed
  for the user. Repeat it on every run while a cheap check shows the step
  isn't done, otherwise show it on the run that caused it.
  `roles/packages/tasks/reminders.yml` holds the ones for installed apps.
- `roles/neovim/files/nvim/`: the Neovim config, copied whole to
  `~/.config/nvim`. Everything loads through `require` from `init.lua`;
  no auto-sourced folders (`plugin/`, `after/`, `lsp/`, `ftplugin/`),
  since copying never deletes a file dropped from the repo. Plugins are
  listed once in `lua/config/pack.lua` (vim.pack); its lockfile stays
  local. Lua is formatted with StyLua (`.stylua.toml` there).
- `.github/workflows/`: lint, auto-merge and branch cleanup.

A new role gets an entry in `site.yml` and a line in the README's roles
list, which stays alphabetical.

## Checking a change

The playbook runs only on macOS and is interactive, so a cloud session
checks with the linters CI runs:

```sh
yamllint --strict . && ansible-lint \
  && shellcheck bootstrap.sh roles/shell/files/update \
  && stylua --check roles/neovim/files
```

The change is done when all four pass. A cloud session may lack some of
them: `pip install ansible ansible-lint yamllint shellcheck-py`, and
StyLua from its GitHub release. Neovim config changes can also be
checked with `nvim --headless` (a release build from GitHub) and
scratch `XDG_*` dirs. The owner tests on a Mac by pulling the branch.

## How the playbook behaves

- Files are copied or templated into `~`, never symlinked. Edits happen in
  the repo and reach `~` on the next apply.
- Per-machine values come from `ansible.builtin.pause` prompts, asked on
  each run, with a default that Enter keeps. A y/N prompt defaults to no.
  Ask only when there's something to do (a missing cask, no key yet).
  Read answers with `| trim | lower | default(<default>, true)`. Add each
  new prompt to the README's Prompts list.
- Every prompt starts with `{{ input_needed }}` (`site.yml`), which rings
  the bell and prints a bold `>> Input needed:` line, so it isn't missed
  after the task output. `bootstrap.sh` has a function of the same name.
- Prompts, and the cheap checks they depend on, live in the role's
  `tasks/ask.yml`, which `site.yml` imports in `pre_tasks` with the role's
  tag, so every question comes before the work, the sudo password
  included (Ansible keeps it, so sudo's timeout doesn't matter). Only the
  cleanup question (backups made during the run) is asked later.
- Defaults are derived, never personal values: the current global config,
  `id -F`, the GitHub owner parsed from the origin remote.
- Every task runs without sudo, except those in `roles/macos/tasks/sudo.yml`
  (tag `macos-sudo`), which sit behind a y/N prompt and a password prompt.
  Both are in `ask.yml`. On no, nothing is read either. On yes, it
  checks as the user first and asks for the password only when something
  would change; `sudo.yml` then only makes the changes.
  A managed laptop must be able to run the rest.
- User data survives every run: replaced files go through `move_aside`,
  `cleanup` asks before deleting, and SSH keys are never deleted.
- Apps (casks) are installed only after a y/N prompt. Casks from
  third-party taps are trusted one at a time with `brew trust --cask`.
- SSH: one Secure Enclave key per Mac, created after a y/N prompt. The
  config sets no `IdentityFile` and keeps OpenSSH's default algorithms.
  Git commit signing is off.

## Ansible style

- `ansible_facts['...']` (or `ansible_facts.x`), since newer ansible-core
  no longer injects `ansible_*` facts as variables.
- Full module names (`ansible.builtin.copy`).
- Commands that only read get `changed_when: false` and
  `check_mode: false`, so `--check` still sees their output.

## macOS pitfalls

- GNU coreutils come before BSD tools on PATH. For macOS-only flags call
  the BSD tool by absolute path: `/bin/ls`, `/usr/bin/stat`, `/usr/bin/sed`.
- `defaults read` may return integers as floats (`KeyRepeat`), so compare
  numerically.
- The `rex` CLI isn't on PATH; it lives inside the app bundle
  (`rex_cli_subpath`). Rex doesn't watch `init.lua`, so the role reloads
  it on every run.

## Writing style

- Wrap at 80 columns in every file (`.yamllint` enforces it for YAML).
  Code blocks may run longer when wrapping hurts.
- Scripts are executable, start with a shebang, then a blank line.
- Comments explain why. No "managed by" headers.
- Section headers in config files: a 70-dash comment line, the title, a
  70-dash comment line.
- Messages printed to the user are short.
- The README describes choices as generic options, not as specific
  machines.

## Commits and PRs

- Commit as `fjhoelsg-bot`
  (`365810547+fjhoelsg-bot@users.noreply.github.com`), unsigned, on a
  branch, and open a PR against `main`.
- The auto-merge workflow turns on rebase auto-merge for `fjhoelsg-bot`
  PRs. The merge still waits for the code owner's review (CODEOWNERS) and
  the lint check.
- Merged bot branches are deleted by the branch-cleanup workflow.
