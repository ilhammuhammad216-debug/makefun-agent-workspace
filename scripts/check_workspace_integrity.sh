#!/usr/bin/env bash
set -euo pipefail

WORKDIR="${WORKDIR:-$HOME/makefun-agent-workspace}"
OFFLINE=0
QUIET=0

usage() {
  cat <<'EOF'
Usage: check_workspace_integrity.sh [--dir <path>] [--offline] [--quiet]

Checks Git state, required AI Digital Agency files, and WORK_QUEUE.md structure
before workspace recovery or checkpointing. Never modifies or deletes files.
EOF
}

while [ "$#" -gt 0 ]; do
  case "$1" in
    --dir)
      WORKDIR="${2:-}"
      shift 2
      ;;
    --offline)
      OFFLINE=1
      shift
      ;;
    --quiet)
      QUIET=1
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

log() {
  if [ "$QUIET" -eq 0 ]; then
    echo "$*"
  fi
}

ERRORS=0
WARNINGS=0

if [ ! -d "$WORKDIR" ]; then
  echo "FAIL: Workspace directory does not exist: $WORKDIR" >&2
  exit 1
fi

if ! git -C "$WORKDIR" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  echo "FAIL: Not a valid Git working tree: $WORKDIR" >&2
  exit 1
fi

if ! HEAD_SHA="$(git -C "$WORKDIR" rev-parse --verify HEAD 2>/dev/null)"; then
  echo "FAIL: Git HEAD cannot be resolved in $WORKDIR" >&2
  exit 1
fi

BRANCH="$(git -C "$WORKDIR" symbolic-ref --short HEAD 2>/dev/null || echo "DETACHED")"

if [ -f "$WORKDIR/.git/index.lock" ]; then
  echo "WARN: Found .git/index.lock (another git process may be running or crashed). Not removing automatically." >&2
  WARNINGS=$((WARNINGS + 1))
fi

UNMERGED="$(git -C "$WORKDIR" diff --name-only --diff-filter=U || true)"
if [ -n "$UNMERGED" ]; then
  echo "FAIL: Unmerged Git conflict files detected:" >&2
  printf '%s\n' "$UNMERGED" >&2
  ERRORS=$((ERRORS + 1))
fi

CORE_FILES=(
  "AGENTS.md"
  "WORK_QUEUE.md"
  "README.md"
  ".agents/skills/make-fun/SKILL.md"
  "automation/DAILY_RUNBOOK.md"
  "scripts/bootstrap_antigravity.sh"
)

MISSING_FILES=()
for rel in "${CORE_FILES[@]}"; do
  if [ ! -s "$WORKDIR/$rel" ]; then
    MISSING_FILES+=("$rel")
    ERRORS=$((ERRORS + 1))
  fi
done

if [ "${#MISSING_FILES[@]}" -gt 0 ]; then
  echo "FAIL: Missing or empty core agency files:" >&2
  printf '  - %s\n' "${MISSING_FILES[@]}" >&2
fi

if [ -s "$WORKDIR/WORK_QUEUE.md" ]; then
  if ! grep -q '^# Work Queue' "$WORKDIR/WORK_QUEUE.md" || \
     ! grep -q '^| ID | Work item | Owner | Status |' "$WORKDIR/WORK_QUEUE.md" || \
     ! grep -Eq '^\| [A-Z0-9_-]+ \|' "$WORKDIR/WORK_QUEUE.md"; then
    echo "FAIL: WORK_QUEUE.md is missing expected header or task table rows." >&2
    ERRORS=$((ERRORS + 1))
  fi
fi

PORCELAIN="$(git -C "$WORKDIR" status --porcelain=v1)"
if [ -z "$PORCELAIN" ]; then
  WORKTREE_STATE="CLEAN"
  DIRTY_COUNT=0
else
  WORKTREE_STATE="DIRTY"
  DIRTY_COUNT="$(printf '%s\n' "$PORCELAIN" | wc -l | tr -d ' ')"
fi

ORIGIN_URL="$(git -C "$WORKDIR" remote get-url origin 2>/dev/null || echo "none")"
SYNC_STATUS="offline-or-unchecked"
AHEAD=0
BEHIND=0

if [ "$OFFLINE" -eq 0 ] && [ "$ORIGIN_URL" != "none" ] && [ "$BRANCH" != "DETACHED" ]; then
  if git -C "$WORKDIR" fetch --quiet origin 2>/dev/null; then
    if git -C "$WORKDIR" rev-parse --verify "origin/$BRANCH" >/dev/null 2>&1; then
      COUNTS="$(git -C "$WORKDIR" rev-list --left-right --count "HEAD...origin/$BRANCH")"
      AHEAD="$(printf '%s' "$COUNTS" | awk '{print $1}')"
      BEHIND="$(printf '%s' "$COUNTS" | awk '{print $2}')"
      if [ "$AHEAD" -eq 0 ] && [ "$BEHIND" -eq 0 ]; then
        SYNC_STATUS="up-to-date"
      elif [ "$AHEAD" -eq 0 ] && [ "$BEHIND" -gt 0 ]; then
        SYNC_STATUS="behind-by-$BEHIND"
      elif [ "$AHEAD" -gt 0 ] && [ "$BEHIND" -eq 0 ]; then
        SYNC_STATUS="ahead-by-$AHEAD"
      else
        SYNC_STATUS="diverged(ahead=$AHEAD,behind=$BEHIND)"
      fi
    else
      SYNC_STATUS="no-remote-branch(origin/$BRANCH)"
    fi
  else
    SYNC_STATUS="fetch-failed-offline"
    WARNINGS=$((WARNINGS + 1))
  fi
fi

log "INTEGRITY SUMMARY"
log "  workspace   : $WORKDIR"
log "  branch/head : $BRANCH ($HEAD_SHA)"
log "  origin      : $ORIGIN_URL"
log "  worktree    : $WORKTREE_STATE (changed_or_untracked=$DIRTY_COUNT)"
log "  remote_sync : $SYNC_STATUS"
log "  core_files  : ${#CORE_FILES[@]} checked, ${#MISSING_FILES[@]} missing"
log "  warnings    : $WARNINGS"
log "  errors      : $ERRORS"

if [ "$ERRORS" -gt 0 ]; then
  exit 1
fi
exit 0
