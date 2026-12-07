#!/usr/bin/env bash
set -euo pipefail

WORKDIR="${WORKDIR:-$HOME/makefun-agent-workspace}"
CHECKPOINT_ROOT="${AGENCY_CHECKPOINT_DIR:-$HOME/.local/share/makefun-agency/checkpoints}"
CHECKPOINT_EXPLICIT=0
if [ -n "${AGENCY_CHECKPOINT_DIR:-}" ]; then CHECKPOINT_EXPLICIT=1; fi
REASON="manual"
EVERY_SECONDS=0
MODE="create"
VERIFY_ID=""
SKIP_INTEGRITY=0

usage() {
  cat <<'EOF'
Usage:
  checkpoint_workspace.sh [--dir <path>] [--checkpoint-dir <path>] [--reason <label>] [--every <seconds>] [--skip-integrity]
  checkpoint_workspace.sh --list [--checkpoint-dir <path>]
  checkpoint_workspace.sh --verify [<id>] [--checkpoint-dir <path>]

Creates a non-destructive local checkpoint (git diff patch, untracked files,
WORK_QUEUE.md snapshot, and SHA-256 checksums) without git commit, push, or rm -rf.
EOF
}

while [ "$#" -gt 0 ]; do
  case "$1" in
    --dir)
      WORKDIR="${2:-}"
      shift 2
      ;;
    --checkpoint-dir)
      CHECKPOINT_ROOT="${2:-}"
      CHECKPOINT_EXPLICIT=1
      shift 2
      ;;
    --reason)
      REASON="${2:-}"
      shift 2
      ;;
    --every)
      EVERY_SECONDS="${2:-0}"
      shift 2
      ;;
    --skip-integrity)
      SKIP_INTEGRITY=1
      shift
      ;;
    --list)
      MODE="list"
      shift
      ;;
    --verify)
      MODE="verify"
      if [ "${2:-}" != "" ] && [[ "${2:-}" != --* ]]; then
        VERIFY_ID="$2"
        shift 2
      else
        shift
      fi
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

resolve_checkpoint_root() {
  if [ "$CHECKPOINT_EXPLICIT" -eq 1 ]; then
    return 0
  fi
  if mkdir -p "$CHECKPOINT_ROOT" 2>/dev/null; then
    return 0
  fi
  local fallback="$WORKDIR/.agency-checkpoints"
  if mkdir -p "$fallback" 2>/dev/null; then
    echo "NOTE: $CHECKPOINT_ROOT is not writable (sandboxed HOME); using workspace fallback $fallback" >&2
    CHECKPOINT_ROOT="$fallback"
    return 0
  fi
  return 1
}

list_checkpoints() {
  resolve_checkpoint_root || true
  if [ ! -d "$CHECKPOINT_ROOT" ]; then
    echo "No checkpoints found at $CHECKPOINT_ROOT"
    return 0
  fi
  local latest=""
  if [ -f "$CHECKPOINT_ROOT/LATEST" ]; then
    latest="$(cat "$CHECKPOINT_ROOT/LATEST")"
  fi
  echo "Checkpoints in $CHECKPOINT_ROOT (latest: ${latest:-none}):"
  local found=0
  while IFS= read -r d; do
    [ -d "$d" ] || continue
    found=1
    local name
    name="$(basename "$d")"
    local marker=""
    if [ "$name" = "$latest" ]; then marker=" [LATEST]"; fi
    local meta_reason="unknown"
    local meta_branch="unknown"
    local meta_dirty="0"
    if [ -f "$d/metadata.txt" ]; then
      meta_reason="$(awk -F': ' '/^reason:/ {print $2}' "$d/metadata.txt" || echo "unknown")"
      meta_branch="$(awk -F': ' '/^branch:/ {print $2}' "$d/metadata.txt" || echo "unknown")"
      meta_dirty="$(awk -F': ' '/^changed_or_untracked:/ {print $2}' "$d/metadata.txt" || echo "0")"
    fi
    echo "  - $name$marker (reason=$meta_reason, branch=$meta_branch, dirty=$meta_dirty)"
  done < <(find "$CHECKPOINT_ROOT" -mindepth 1 -maxdepth 1 -type d | sort)
  if [ "$found" -eq 0 ]; then
    echo "  (none)"
  fi
}

verify_checkpoint() {
  resolve_checkpoint_root || true
  local target_id="$VERIFY_ID"
  if [ -z "$target_id" ]; then
    if [ ! -f "$CHECKPOINT_ROOT/LATEST" ]; then
      echo "FAIL: No LATEST checkpoint marker at $CHECKPOINT_ROOT/LATEST" >&2
      return 1
    fi
    target_id="$(cat "$CHECKPOINT_ROOT/LATEST")"
  fi
  local cp_dir="$CHECKPOINT_ROOT/$target_id"
  if [ ! -f "$cp_dir/checksums.sha256" ]; then
    echo "FAIL: Missing checksums.sha256 in $cp_dir" >&2
    return 1
  fi
  (cd "$cp_dir" && sha256sum -c checksums.sha256)
  echo "Checkpoint verified OK: $cp_dir"
}

is_sensitive_relpath() {
  local p="$1"
  local base
  base="$(basename "$p")"
  case "$base" in
    .env|.env.*|*.pem|*.key|*.p12|*.pfx|*keypair*|*seed*|*mnemonic*|*credentials*|*secret*)
      return 0
      ;;
  esac
  case "$p" in
    .git/*|*/.git/*)
      return 0
      ;;
  esac
  return 1
}

create_one_checkpoint() {
  if [ ! -d "$WORKDIR/.git" ]; then
    echo "FAIL: Workspace is not a Git repository: $WORKDIR" >&2
    return 1
  fi

  if [ "$SKIP_INTEGRITY" -eq 0 ] && [ -x "$WORKDIR/scripts/check_workspace_integrity.sh" ]; then
    bash "$WORKDIR/scripts/check_workspace_integrity.sh" --dir "$WORKDIR" --offline --quiet
  fi

  resolve_checkpoint_root
  mkdir -p "$CHECKPOINT_ROOT"
  local ts
  ts="$(date -u +%Y%m%d-%H%M%SZ)"
  local cp_id="$ts"
  local suffix=1
  while [ -e "$CHECKPOINT_ROOT/$cp_id" ]; do
    cp_id="${ts}-${suffix}"
    suffix=$((suffix + 1))
  done

  local cp_dir="$CHECKPOINT_ROOT/$cp_id"
  mkdir -p "$cp_dir/untracked"

  local branch head_sha status_out dirty_count untracked_count
  branch="$(git -C "$WORKDIR" symbolic-ref --short HEAD 2>/dev/null || echo "DETACHED")"
  head_sha="$(git -C "$WORKDIR" rev-parse HEAD)"
  status_out="$(git -C "$WORKDIR" status --porcelain=v1)"
  if [ -z "$status_out" ]; then
    dirty_count=0
  else
    dirty_count="$(printf '%s\n' "$status_out" | wc -l | tr -d ' ')"
  fi

  printf '%s\n' "$status_out" > "$cp_dir/git_status.txt"
  git -C "$WORKDIR" diff HEAD > "$cp_dir/worktree.patch" || true
  if [ -f "$WORKDIR/WORK_QUEUE.md" ]; then
    cp "$WORKDIR/WORK_QUEUE.md" "$cp_dir/WORK_QUEUE.snapshot.md"
  fi

  untracked_count=0
  local skipped_count=0
  : > "$cp_dir/skipped_sensitive.txt"
  while IFS= read -r -d '' rel; do
    if is_sensitive_relpath "$rel"; then
      printf '%s\n' "$rel" >> "$cp_dir/skipped_sensitive.txt"
      skipped_count=$((skipped_count + 1))
      continue
    fi
    if [ -f "$WORKDIR/$rel" ]; then
      local dest_dir
      dest_dir="$cp_dir/untracked/$(dirname "$rel")"
      mkdir -p "$dest_dir"
      cp -p "$WORKDIR/$rel" "$cp_dir/untracked/$rel"
      untracked_count=$((untracked_count + 1))
    fi
  done < <(git -C "$WORKDIR" ls-files --others --exclude-standard -z)

  cat > "$cp_dir/metadata.txt" <<EOF
timestamp_utc: $ts
checkpoint_id: $cp_id
reason: $REASON
workspace: $WORKDIR
branch: $branch
head_sha: $head_sha
changed_or_untracked: $dirty_count
untracked_backed_up: $untracked_count
sensitive_skipped: $skipped_count
EOF

  (
    cd "$cp_dir"
    find . -maxdepth 1 -type f ! -name 'checksums.sha256' -printf '%P\n' | sort
    if [ -d "untracked" ]; then
      find untracked -type f | sort
    fi
  ) | while IFS= read -r rel_item; do
    [ -n "$rel_item" ] || continue
    (cd "$cp_dir" && sha256sum "$rel_item")
  done > "$cp_dir/checksums.sha256"

  printf '%s\n' "$cp_id" > "$CHECKPOINT_ROOT/LATEST"

  local patch_bytes
  patch_bytes="$(wc -c < "$cp_dir/worktree.patch" | tr -d ' ')"
  echo "Checkpoint saved: $cp_dir"
  echo "  branch=$branch head=${head_sha:0:10} dirty=$dirty_count patch_bytes=$patch_bytes untracked_backed_up=$untracked_count sensitive_skipped=$skipped_count"
}

if [ "$MODE" = "list" ]; then
  list_checkpoints
  exit 0
elif [ "$MODE" = "verify" ]; then
  verify_checkpoint
  exit $?
fi

if [ "$EVERY_SECONDS" -gt 0 ]; then
  echo "Starting periodic local checkpoints every ${EVERY_SECONDS}s (Ctrl+C to stop; no git commit/push will run)."
  while true; do
    create_one_checkpoint
    sleep "$EVERY_SECONDS"
  done
else
  create_one_checkpoint
fi
