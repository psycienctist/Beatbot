#!/usr/bin/env bash
set -euo pipefail

REMOTE="${REMOTE:-origin}"
BACKUP_BRANCH="${BACKUP_BRANCH:-backup}"
PUSH=false
TAG=""

usage() {
  cat >&2 <<'EOF'
Usage: rollback-to-known-good.sh <tag-or-commit> [--push]

Without --push, print the rollback target and perform no mutation.
With --push, require the explicit ROLLBACK_CONFIRM=YES environment variable,
then update origin/main to the selected known-good commit.

Examples:
  ./scripts/rollback-to-known-good.sh known-good/2026-12-30-before-preset-work
  ROLLBACK_CONFIRM=YES ./scripts/rollback-to-known-good.sh known-good/2026-12-30-before-preset-work --push
EOF
  exit 2
}

for arg in "$@"; do
  case "$arg" in
    --push) PUSH=true ;;
    -h|--help) usage ;;
    -*) echo "Error: unknown option: $arg" >&2; usage ;;
    *)
      if [[ -n "$TAG" ]]; then
        echo "Error: only one tag or commit may be supplied." >&2
        usage
      fi
      TAG="$arg"
      ;;
  esac
done

[[ -n "$TAG" ]] || usage

ROOT="$(git rev-parse --show-toplevel 2>/dev/null)" || {
  echo "Error: run this command inside the BeatBot Git repository." >&2
  exit 1
}
cd "$ROOT"

git fetch "$REMOTE" --prune

if git rev-parse --verify --quiet "refs/tags/$TAG" >/dev/null; then
  TARGET_SHA="$(git rev-list -n 1 "$TAG")"
elif git rev-parse --verify --quiet "$TAG^{commit}" >/dev/null; then
  TARGET_SHA="$(git rev-list -n 1 "$TAG^{commit}")"
elif git ls-remote --exit-code --refs "$REMOTE" "refs/tags/$TAG" >/dev/null 2>&1; then
  git fetch "$REMOTE" "refs/tags/$TAG:refs/tags/$TAG"
  TARGET_SHA="$(git rev-list -n 1 "$TAG")"
else
  echo "Error: cannot resolve known-good tag or commit: $TAG" >&2
  exit 1
fi

TARGET_SUBJECT="$(git show -s --format='%s' "$TARGET_SHA")"
CURRENT_SHA="$(git rev-parse "${REMOTE}/main")"
BACKUP_SHA="$(git ls-remote --refs "$REMOTE" "refs/heads/$BACKUP_BRANCH" | awk '{print $1}')"

cat <<EOF
Rollback target:
  reference: $TAG
  commit:    $TARGET_SHA
  subject:   $TARGET_SUBJECT
Current ${REMOTE}/main:
  commit:    $CURRENT_SHA
Current ${REMOTE}/${BACKUP_BRANCH}:
  commit:    ${BACKUP_SHA:-missing}
EOF

if [[ "$PUSH" != true ]]; then
  echo
  echo "Dry run only: no files, branches, or deployments were changed."
  echo "Use ROLLBACK_CONFIRM=YES with --push to update ${REMOTE}/main."
  exit 0
fi

if [[ "${ROLLBACK_CONFIRM:-}" != "YES" ]]; then
  echo "Error: live rollback requires ROLLBACK_CONFIRM=YES." >&2
  echo "No changes were made." >&2
  exit 1
fi

if [[ -n "$(git status --porcelain)" ]]; then
  echo "Error: working tree is not clean. Commit or stash changes before rollback." >&2
  exit 1
fi

if [[ "$TARGET_SHA" == "$CURRENT_SHA" ]]; then
  echo "${REMOTE}/main is already at $TARGET_SHA; nothing to push."
  exit 0
fi

echo "Pushing rollback to ${REMOTE}/main..."
git push --force-with-lease="$REMOTE/main:$CURRENT_SHA" "$REMOTE" "$TARGET_SHA:refs/heads/main"
echo "Rollback complete. Verify the live app and record the rollback in SPEAKEASY.md."
