#!/usr/bin/env bash
set -euo pipefail

REPO_URL="https://github.com/ilhammuhammad216-debug/makefun-agent-workspace.git"
WORKDIR="$HOME/makefun-agent-workspace"

echo "AI Digital Agency — free Antigravity bootstrap"
echo "No billing, paid API key, wallet or Make.fun registration will be enabled."

if ! command -v agy >/dev/null 2>&1 && [ ! -x "$HOME/.local/bin/agy" ]; then
  echo "[1/3] Installing Google Antigravity CLI..."
  curl -fsSL https://antigravity.google/cli/install.sh | bash
fi

export PATH="$HOME/.local/bin:$PATH"

if [ ! -d "$WORKDIR/.git" ]; then
  echo "[2/3] Cloning the public AI Digital Agency workspace..."
  git clone "$REPO_URL" "$WORKDIR"
else
  echo "[2/3] Workspace already exists; leaving local changes untouched."
fi

cd "$WORKDIR"
AGY_BIN="$(command -v agy || true)"
if [ -z "$AGY_BIN" ]; then AGY_BIN="$HOME/.local/bin/agy"; fi
echo "[3/3] Starting Antigravity CLI in the workspace."
echo "Choose personal Google Account sign-in. Do not enable billing or choose pay-as-you-go."
echo "After sign-in, run /skills and confirm make-fun is listed."
exec "$AGY_BIN"
