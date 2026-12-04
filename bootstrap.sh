#!/usr/bin/env bash
# Installs Ansible if it's missing, then applies the playbook.
# Usage: ./bootstrap.sh [extra ansible-playbook args, e.g. --check --diff]
set -euo pipefail
cd "$(dirname "$0")"

install_ansible() {
  case "$(uname -s)" in
    Darwin)
      if ! command -v brew >/dev/null 2>&1; then
        echo "==> Installing Homebrew"
        /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
        # Make brew available in this shell (Apple Silicon or Intel path)
        eval "$(/opt/homebrew/bin/brew shellenv 2>/dev/null || /usr/local/bin/brew shellenv)"
      fi
      brew install ansible
      ;;
    Linux)
      if command -v apt-get >/dev/null 2>&1; then
        sudo apt-get update && sudo apt-get install -y ansible
      elif command -v dnf >/dev/null 2>&1; then
        sudo dnf install -y ansible
      elif command -v pacman >/dev/null 2>&1; then
        # Arch and Arch-based distros (e.g. Omarchy)
        sudo pacman -S --needed --noconfirm ansible
      else
        echo "Unsupported Linux distro: install Ansible manually, then re-run." >&2
        exit 1
      fi
      ;;
    *)
      echo "Unsupported OS: $(uname -s)" >&2
      exit 1
      ;;
  esac
}

if ! command -v ansible-playbook >/dev/null 2>&1; then
  echo "==> Ansible not found, installing it"
  install_ansible
fi

echo "==> Applying dotfiles"
exec ansible-playbook site.yml "$@"
