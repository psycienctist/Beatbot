#!/usr/bin/env bash
set -euo pipefail

REMOTE="${REMOTE:-origin}"
BACKUP_BRANCH="${BACKUP_BRANCH:-backup}"
TAG_PREFIX="${TAG_PREFIX:-known-good}"
SLUG="${1:-before-change}"

ROOT="$(git rev-parse --show-toplevel 2>/dev/null)" || {
  echo "Error: run this command inside the BeatBot Git repository." >&2
  exit 1
}
cd "$ROOT"

if [[ -n "$(git status --porcelain)" ]]; then
  echo "Error: working tree is not clean. Commit or stash changes before making a recovery point." >&2
  exit 1
fi

if [[ "$SLUG" == -* || ! "$SLUG" =~ ^[A-Za-z0-9._-]+$ ]]; then
  echo "Usage: $0 [tag-suffix]" >&2
  echo "Example: $0 before-preset-work" >&2
  exit 2
fi

echo "Fetching $REMOTE..."
git fetch "$REMOTE" --prune

MAIN_SHA="$(git rev-parse "${REMOTE}/main")"
TAG="${TAG_PREFIX}/$(date -u +%F)-${SLUG}"

if git show-ref --tags --verify --quiet "refs/tags/$TAG" || git ls-remote --exit-code --refs "$REMOTE" "refs/tags/$TAG" >/dev/null 2>&1; then
  echo "Error: recovery tag already exists: $TAG" >&2
  echo "Choose a different suffix so existing recovery points are never overwritten." >&2
  exit 1
fi

echo "Current ${REMOTE}/main: $MAIN_SHA"
echo "Updating ${REMOTE}/${BACKUP_BRANCH} to that exact commit..."
git push --force "$REMOTE" "${REMOTE}/main:refs/heads/${BACKUP_BRANCH}"

BACKUP_SHA="$(git ls-remote --refs "$REMOTE" "refs/heads/${BACKUP_BRANCH}" | awk '{print $1}')"
if [[ "$MAIN_SHA" != "$BACKUP_SHA" ]]; then
  echo "Error: backup verification failed." >&2
  echo "main:   $MAIN_SHA" >&2
  echo "backup: ${BACKUP_SHA:-missing}" >&2
  exit 1
fi

echo "Creating annotated recovery tag $TAG..."
git tag -a "$TAG" "$MAIN_SHA" -m "Known-good BeatBot baseline before ${SLUG}"
git push "$REMOTE" "refs/tags/$TAG"

echo
printf 'Recovery point created successfully:\n'
printf '  commit: %s\n' "$MAIN_SHA"
printf '  branch: %s/%s\n' "$REMOTE" "$BACKUP_BRANCH"
printf '  tag:    %s\n' "$TAG"
printf '\nRollback command:\n  ./scripts/rollback-to-known-good.sh %s\n' "$TAG"
