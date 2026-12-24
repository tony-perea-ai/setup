#!/usr/bin/env bash
# Zero-secret clean-OS bootstrap for tony-perea-ai agent environment.
# Usage: curl -fsSL https://raw.githubusercontent.com/tony-perea-ai/setup/main/setup.sh | bash
set -euo pipefail

# Reconnect interactive terminal stdin when invoked via `curl ... | bash`
if [ ! -t 0 ] && ( : </dev/tty ) 2>/dev/null; then
  exec </dev/tty
fi

PY_BIN="python3"
command -v python3 >/dev/null 2>&1 || PY_BIN="python"

# 1. Install missing OS prerequisites automatically on Debian/Ubuntu/WSL2 or macOS Homebrew
if command -v apt-get >/dev/null 2>&1; then
  MISSING=()
  command -v git >/dev/null 2>&1 || MISSING+=(git)
  command -v gh >/dev/null 2>&1 || MISSING+=(gh)
  command -v openssl >/dev/null 2>&1 || MISSING+=(openssl)
  command -v python3 >/dev/null 2>&1 || MISSING+=(python3)
  python3 -m venv --help >/dev/null 2>&1 || MISSING+=(python3-venv)
  if [ "${#MISSING[@]}" -gt 0 ]; then
    echo "[setup] Installing prerequisites: ${MISSING[*]}"
    sudo apt-get update -qq && sudo apt-get install -y "${MISSING[@]}"
  fi
elif command -v brew >/dev/null 2>&1; then
  for pkg in git gh openssl python3; do
    command -v "$pkg" >/dev/null 2>&1 || brew install "$pkg"
  done
fi

for req in git gh openssl "$PY_BIN"; do
  command -v "$req" >/dev/null 2>&1 || {
    echo "[setup] Missing required binary: $req (on Windows 11, run inside WSL2 Ubuntu or install Git + GitHub CLI + Python)" >&2
    exit 1
  }
done

# 2. Authenticate GitHub CLI as tony-perea-ai with repo + project scopes
if ! gh api repos/tony-perea-ai/sdd-ledger --jq .full_name >/dev/null 2>&1; then
  echo "[setup] Sign in to GitHub account 'tony-perea-ai' in your browser..."
  gh auth login -h github.com -p https -w -s repo,project,workflow,read:org
elif ! gh auth status 2>&1 | grep -q "project"; then
  echo "[setup] Adding GitHub Projects scope..."
  gh auth refresh -h github.com -s repo,project,workflow,read:org
fi
gh auth setup-git >/dev/null 2>&1 || true

# 3. Clone or update private sdd-ledger and run one-stop installer
TARGET="$HOME/.agents/skills/sdd-ledger"
mkdir -p "$(dirname "$TARGET")"
if [ ! -d "$TARGET/.git" ]; then
  gh repo clone tony-perea-ai/sdd-ledger "$TARGET"
else
  git -C "$TARGET" pull --ff-only
fi

bash "$TARGET/install.sh"
echo "[setup] Done. Open a new agy, claude, or codex session in any directory."
