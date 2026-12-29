#!/usr/bin/env bash

# Installs Ansible if it's missing, then applies the playbook.
# Usage: ./bootstrap.sh [extra ansible-playbook args, e.g. --check --diff]
set -euo pipefail

install_ansible() {
  if ! command -v brew >/dev/null 2>&1; then
    echo "==> Installing Homebrew"
    brew_url="https://raw.githubusercontent.com/Homebrew/install/HEAD"
    /bin/bash -c "$(curl -fsSL "$brew_url/install.sh")"
    # Make brew available in this shell (Apple Silicon or Intel path)
    if [ -x /opt/homebrew/bin/brew ]; then
      eval "$(/opt/homebrew/bin/brew shellenv)"
    else
      eval "$(/usr/local/bin/brew shellenv)"
    fi
  fi
  brew install ansible
}

cd "$(dirname "$0")"

if [ "$(uname -s)" != Darwin ]; then
  echo "Only macOS is supported for now." >&2
  exit 1
fi

if ! command -v ansible-playbook >/dev/null 2>&1; then
  echo "==> Ansible not found, installing it"
  install_ansible
fi

print_reminders() {
  local bold="" reset=""
  if [ -t 1 ]; then
    bold=$(tput bold) reset=$(tput sgr0)
  fi
  echo
  echo "╭───────────╮"
  echo "│ ${bold}Reminders${reset} │"
  echo "╰───────────╯"
  while IFS= read -r line; do
    echo "  • $line"
  done <"$1"
}

# Same look as the playbook's prompts (input_needed in site.yml).
input_needed() {
  printf '\a\n%s>> Input needed:%s\n' "$(tput bold)$(tput setaf 5)" \
    "$(tput sgr0)" >&2
}

echo "==> Applying dotfiles"
# The playbook writes its reminders here, so they print after the recap.
reminders_file=$(mktemp)
trap 'rm -f "$reminders_file"' EXIT
ansible-playbook site.yml -e "reminders_file=$reminders_file" "$@"

if command -v gh >/dev/null 2>&1 && [ -t 0 ] \
  && ! gh auth status >/dev/null 2>&1; then
  input_needed
  read -r -p "Sign in to GitHub CLI? [y/N] " answer
  case "$answer" in
    [yY]*) gh auth login ;;
  esac
fi

if [ -s "$reminders_file" ]; then
  print_reminders "$reminders_file"
fi
