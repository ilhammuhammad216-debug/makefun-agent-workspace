#!/usr/bin/env bash
set -euo pipefail

REPO_URL="${REPO_URL:-https://github.com/ilhammuhammad216-debug/makefun-agent-workspace.git}"
WORKDIR="${WORKDIR:-$HOME/makefun-agent-workspace}"
CHECKPOINT_ROOT="${AGENCY_CHECKPOINT_DIR:-$HOME/.local/share/makefun-agency/checkpoints}"
CHECKPOINT_EXPLICIT=0
if [ -n "${AGENCY_CHECKPOINT_DIR:-}" ]; then CHECKPOINT_EXPLICIT=1; fi
OFFLINE=0
NO_INSTALL=0
LAUNCH_AGY=0
RESUME_LAST=0

usage() {
  cat <<'EOF'
Usage: recover_workspace.sh [options]

Persistent workspace & non-destructive auto-recovery for AI Digital Agency
in Google Cloud Shell (Android / desktop).

Options:
  --dir <path>             Target workspace directory (default: ~/makefun-agent-workspace)
  --repo-url <url>         Git repository URL for initial clone
  --checkpoint-dir <path>  Local checkpoint storage directory
  --offline                Skip network clone/fetch and Antigravity install
  --no-install             Do not install Antigravity CLI if missing
  --launch                 Start Antigravity CLI in the workspace after recovery
  --resume-last            With --launch, pass -c to continue latest agy session
  -h, --help               Show this help message
EOF
}

while [ "$#" -gt 0 ]; do
  case "$1" in
    --dir)
      WORKDIR="${2:-}"
      shift 2
      ;;
    --repo-url)
      REPO_URL="${2:-}"
      shift 2
      ;;
    --checkpoint-dir)
      CHECKPOINT_ROOT="${2:-}"
      CHECKPOINT_EXPLICIT=1
      shift 2
      ;;
    --offline)
      OFFLINE=1
      shift
      ;;
    --no-install)
      NO_INSTALL=1
      shift
      ;;
    --launch)
      LAUNCH_AGY=1
      shift
      ;;
    --resume-last)
      RESUME_LAST=1
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Unknown option: $1" >&2
      usage >&2
      exit 2
      ;;
  esac
done

echo "=== AI Digital Agency — Persistent Workspace & Auto-Recovery ==="
echo "Policy: Rp0 / non-destructive (never deletes local changes, never auto-commits/pushes)."

# Step 1: Detect existing repository or clone safely if absent
if [ -d "$WORKDIR/.git" ]; then
  echo "[1/5] Existing workspace detected at: $WORKDIR"
elif [ -e "$WORKDIR" ]; then
  if [ -n "$(ls -A "$WORKDIR" 2>/dev/null || true)" ]; then
    echo "FAIL: $WORKDIR exists and is not empty, but has no .git directory." >&2
    echo "Refusing to overwrite existing files. Move or inspect $WORKDIR manually." >&2
    exit 1
  fi
  if [ "$OFFLINE" -eq 1 ]; then
    echo "FAIL: Workspace $WORKDIR is not initialized and --offline prevents cloning." >&2
    exit 1
  fi
  echo "[1/5] Empty directory found; cloning workspace from $REPO_URL..."
  git clone "$REPO_URL" "$WORKDIR"
else
  if [ "$OFFLINE" -eq 1 ]; then
    echo "FAIL: Workspace $WORKDIR does not exist and --offline prevents cloning." >&2
    exit 1
  fi
  echo "[1/5] Workspace not found; cloning from $REPO_URL..."
  git clone "$REPO_URL" "$WORKDIR"
fi

# Step 2: Check integrity and Git status before any sync
echo "[2/5] Checking file integrity and Git status..."
INTEGRITY_ARGS=(--dir "$WORKDIR")
if [ "$OFFLINE" -eq 1 ]; then
  INTEGRITY_ARGS+=(--offline)
fi

if [ -x "$WORKDIR/scripts/check_workspace_integrity.sh" ] || [ -f "$WORKDIR/scripts/check_workspace_integrity.sh" ]; then
  if ! bash "$WORKDIR/scripts/check_workspace_integrity.sh" "${INTEGRITY_ARGS[@]}"; then
    echo "WARN: Integrity check reported issues. Attempting emergency local checkpoint before stopping." >&2
    if [ -f "$WORKDIR/scripts/checkpoint_workspace.sh" ]; then
      if [ "$CHECKPOINT_EXPLICIT" -eq 1 ]; then
        bash "$WORKDIR/scripts/checkpoint_workspace.sh" --dir "$WORKDIR" --checkpoint-dir "$CHECKPOINT_ROOT" --reason "emergency-integrity-fail" --skip-integrity || true
      else
        bash "$WORKDIR/scripts/checkpoint_workspace.sh" --dir "$WORKDIR" --reason "emergency-integrity-fail" --skip-integrity || true
      fi
    fi
    exit 1
  fi
else
  echo "FAIL: Missing scripts/check_workspace_integrity.sh in $WORKDIR" >&2
  exit 1
fi

# Step 3: Preserve local changes & safely fast-forward from GitHub only when clean
echo "[3/5] Protecting local work and checking GitHub updates..."
PORCELAIN="$(git -C "$WORKDIR" status --porcelain=v1)"
BRANCH="$(git -C "$WORKDIR" symbolic-ref --short HEAD 2>/dev/null || echo "DETACHED")"

if [ -n "$PORCELAIN" ]; then
  echo "Local uncommitted changes detected; creating pre-recovery checkpoint (preserving all local edits)..."
  if [ "$CHECKPOINT_EXPLICIT" -eq 1 ]; then
    bash "$WORKDIR/scripts/checkpoint_workspace.sh" --dir "$WORKDIR" --checkpoint-dir "$CHECKPOINT_ROOT" --reason "pre-recovery"
  else
    bash "$WORKDIR/scripts/checkpoint_workspace.sh" --dir "$WORKDIR" --reason "pre-recovery"
  fi
  if [ "$OFFLINE" -eq 0 ] && [ "$BRANCH" != "DETACHED" ] && git -C "$WORKDIR" rev-parse --verify "origin/$BRANCH" >/dev/null 2>&1; then
    COUNTS="$(git -C "$WORKDIR" rev-list --left-right --count "HEAD...origin/$BRANCH")"
    BEHIND="$(printf '%s' "$COUNTS" | awk '{print $2}')"
    if [ "$BEHIND" -gt 0 ]; then
      echo "NOTE: origin/$BRANCH has $BEHIND newer commit(s), skipped pull to protect your dirty working tree."
      echo "      Review changes first, then sync manually when ready (e.g. git diff / git stash && git pull --ff-only)."
    fi
  fi
else
  if [ "$OFFLINE" -eq 0 ] && [ "$BRANCH" != "DETACHED" ]; then
    if git -C "$WORKDIR" rev-parse --verify "origin/$BRANCH" >/dev/null 2>&1; then
      COUNTS="$(git -C "$WORKDIR" rev-list --left-right --count "HEAD...origin/$BRANCH")"
      AHEAD="$(printf '%s' "$COUNTS" | awk '{print $1}')"
      BEHIND="$(printf '%s' "$COUNTS" | awk '{print $2}')"
      if [ "$AHEAD" -eq 0 ] && [ "$BEHIND" -gt 0 ]; then
        echo "Working tree is clean and behind origin/$BRANCH by $BEHIND commit(s); running fast-forward pull..."
        if ! git -C "$WORKDIR" pull --ff-only origin "$BRANCH"; then
          echo "WARN: Fast-forward pull failed (network unreachable or non-fast-forward). Keeping local state." >&2
        fi
      elif [ "$AHEAD" -gt 0 ] && [ "$BEHIND" -gt 0 ]; then
        echo "WARN: Local branch $BRANCH and origin/$BRANCH have diverged (ahead=$AHEAD, behind=$BEHIND). Skipping pull."
      else
        echo "Working tree is clean and up to date with origin/$BRANCH."
      fi
    fi
  else
    echo "Working tree is clean (offline or detached HEAD; remote pull skipped)."
  fi
fi

# Step 4: Restore WORK_QUEUE.md summary & checkpoint status
echo "[4/5] Restoring work queue and task status from WORK_QUEUE.md:"
awk -F'|' '
  /^\| [A-Z0-9_-]+ \|/ {
    id=$2; item=$3; status=$5; next_act=$7;
    gsub(/^ +| +$/, "", id);
    if (id == "ID") next;
    gsub(/^ +| +$/, "", item);
    gsub(/^ +| +$/, "", status);
    gsub(/^ +| +$/, "", next_act);
    printf("  - %-12s | %-28s | %s\n      Next: %s\n", id, status, item, next_act);
  }
' "$WORKDIR/WORK_QUEUE.md"

if [ -f "$CHECKPOINT_ROOT/LATEST" ]; then
  echo "  Latest local checkpoint: $CHECKPOINT_ROOT/$(cat "$CHECKPOINT_ROOT/LATEST")"
elif [ -f "$WORKDIR/.agency-checkpoints/LATEST" ]; then
  echo "  Latest local checkpoint: $WORKDIR/.agency-checkpoints/$(cat "$WORKDIR/.agency-checkpoints/LATEST")"
fi

# Step 5: Verify Antigravity CLI and print reconnect prompt
echo "[5/5] Checking Antigravity CLI & session state..."
export PATH="$HOME/.local/bin:$PATH"
AGY_BIN="$(command -v agy || true)"
if [ -z "$AGY_BIN" ] && [ -x "$HOME/.local/bin/agy" ]; then
  AGY_BIN="$HOME/.local/bin/agy"
fi

if [ -z "$AGY_BIN" ] && [ "$OFFLINE" -eq 0 ] && [ "$NO_INSTALL" -eq 0 ]; then
  echo "Antigravity CLI not found; installing via official installer..."
  curl -fsSL https://antigravity.google/cli/install.sh | bash
  AGY_BIN="$(command -v agy || echo "$HOME/.local/bin/agy")"
fi

if [ -n "$AGY_BIN" ] && [ -x "$AGY_BIN" ]; then
  echo "  Antigravity CLI: $AGY_BIN ($("$AGY_BIN" --version 2>/dev/null || echo "version unknown"))"
else
  echo "  Antigravity CLI: not installed (run official installer when online)"
fi

BRAIN_DIR="$HOME/.gemini/antigravity-cli/brain"
if [ -d "$BRAIN_DIR" ]; then
  SESS_COUNT="$(find "$BRAIN_DIR" -mindepth 1 -maxdepth 1 -type d 2>/dev/null | wc -l | tr -d ' ')"
  echo "  Recorded Antigravity sessions on disk: $SESS_COUNT"
fi

echo ""
echo "=== Reconnect AI Resume Prompt (copy into agy if starting fresh) ==="
echo "Read AGENTS.md, WORK_QUEUE.md, and automation/RECONNECT_RESUME_PROCEDURE.md. Run bash scripts/check_workspace_integrity.sh --offline, summarize active/pending tasks in WORK_QUEUE.md, and continue the highest-priority approved task without overwriting local changes or committing/pushing without my approval."

if [ "$LAUNCH_AGY" -eq 1 ]; then
  if [ -z "$AGY_BIN" ] || [ ! -x "$AGY_BIN" ]; then
    echo "FAIL: Cannot launch Antigravity CLI; binary not found." >&2
    exit 1
  fi
  cd "$WORKDIR"
  if [ "$RESUME_LAST" -eq 1 ]; then
    exec "$AGY_BIN" -c
  else
    exec "$AGY_BIN"
  fi
fi
