#!/usr/bin/env bash
set -euo pipefail

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
demo_path="$(cd "$script_dir/../../sast-comparison-demo" && pwd)"

run_demo_check() {
  local branch="$1"
  shift
  local original_branch

  if [[ -n "$(git -C "$demo_path" status --porcelain)" ]]; then
    echo "The demo worktree must be clean before verification." >&2
    return 1
  fi

  original_branch="$(git -C "$demo_path" branch --show-current)"
  if [[ -z "$original_branch" ]]; then
    echo "Verification requires a named branch to be checked out." >&2
    return 1
  fi

  restore_branch() {
    git -C "$demo_path" switch --quiet "$original_branch"
  }
  trap restore_branch EXIT

  git -C "$demo_path" switch --quiet "$branch"
  (cd "$demo_path" && DEMO_REPO="$demo_path" timeout 60s "$@")
}
