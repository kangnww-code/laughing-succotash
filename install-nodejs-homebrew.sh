#!/usr/bin/env bash
# install-nodejs-homebrew.sh
# Installs Homebrew (if not already installed), then installs Node.js via Homebrew.

set -euo pipefail

# ── 0. Root check ─────────────────────────────────────────────────────────────
if [[ "$(id -u)" -eq 0 ]]; then
  echo "ERROR: Homebrew must NOT be run as root." >&2
  echo "       Please re-run this script as a regular (non-root) user." >&2
  exit 1
fi

# ── 1. Install Homebrew ──────────────────────────────────────────────────────
if ! command -v brew &>/dev/null; then
  echo ">>> Installing Homebrew..."
  NONINTERACTIVE=1 /bin/bash -c \
    "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

  # Add brew to PATH for the current session
  if [[ -d /home/linuxbrew/.linuxbrew ]]; then
    eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"
  elif [[ -d ~/.linuxbrew ]]; then
    eval "$(~/.linuxbrew/bin/brew shellenv)"
  fi

  # Persist PATH to shell profile
  SHELL_RC="$HOME/.bashrc"
  [[ -f "$HOME/.zshrc" ]] && SHELL_RC="$HOME/.zshrc"
  if ! grep -q "brew shellenv" "$SHELL_RC" 2>/dev/null; then
    echo '' >> "$SHELL_RC"
    echo 'eval "$($(brew --prefix)/bin/brew shellenv)"' >> "$SHELL_RC"
    echo ">>> Added Homebrew to $SHELL_RC"
  fi
else
  echo ">>> Homebrew already installed: $(brew --version | head -1)"
fi

# ── 2. Install Node.js ────────────────────────────────────────────────────────
echo ">>> Installing Node.js via Homebrew..."
brew install node

echo ""
echo ">>> Done!"
echo "    node  : $(node --version)"
echo "    npm   : $(npm --version)"
