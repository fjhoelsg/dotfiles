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
      ;;
    Linux)
      if command -v apt-get >/dev/null 2>&1; then
        sudo apt-get update && sudo apt-get install -y ansible
      elif command -v dnf >/dev/null 2>&1; then
        sudo dnf install -y ansible
      elif command -v pacman >/dev/null 2>&1; then
        sudo pacman -S --needed --noconfirm ansible
      else
        echo "Unsupported Linux distro." >&2
        echo "Install Ansible manually, then re-run." >&2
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
