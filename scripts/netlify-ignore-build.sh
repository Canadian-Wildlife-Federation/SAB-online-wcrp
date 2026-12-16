#!/usr/bin/env bash
# Netlify should publish QA branches only after GitHub Actions commits _book.
set -euo pipefail

case "${CONTEXT:-}" in
  branch-deploy|deploy-preview) ;;
  *) exit 1 ;; # Keep the existing production build behavior.
esac

ref="${COMMIT_REF:-HEAD}"
if ! git rev-parse --verify "${ref}^" >/dev/null 2>&1; then
  echo "Cannot inspect the previous commit; allow the Netlify build."
  exit 1
fi
if ! changed=$(git diff --name-only "${ref}^" "$ref" -- _book); then
  echo "Cannot inspect rendered changes; allow the Netlify build."
  exit 1
fi
if [[ -n "$changed" ]]; then
  echo "Rendered book changed; allow the Netlify build."
  exit 1
fi
echo "No rendered book changes; wait for the GitHub Actions render."
exit 0
