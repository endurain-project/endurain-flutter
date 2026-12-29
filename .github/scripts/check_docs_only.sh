#!/usr/bin/env bash
# Prints docs-only=true when a pull request run can skip the jobs that build and
# test the app, and docs-only=false otherwise. It can when only .md files
# changed, either
#   - in the whole pull request, or
#   - in the latest push, if this workflow passed for the commit before it.
#     Without that condition a documentation push would hide a failed run.
#
# Expects the merge commit of the pull request to be checked out with its
# parents, and these variables:
#   HEAD_SHA      the pull request's latest commit
#   BEFORE_SHA    the latest commit before the push; empty when the run was not
#                 started by a push
#   REPOSITORY    owner/name
#   WORKFLOW_REF  owner/name/.github/workflows/<file>@<ref>
#   GH_TOKEN      for gh, with read access to Actions
set -euo pipefail

# --no-renames, so a source file renamed to .md still counts as a code change.
only_docs_between() {
  local changed
  changed="$(git diff --no-renames --name-only "$1" "$2")"
  [[ -n "$changed" ]] && ! grep --quiet --invert-match '\.md$' <<< "$changed"
}

passed_before() {
  local workflow="${WORKFLOW_REF%@*}"
  local passed
  passed="$(gh api --method GET \
    "repos/$REPOSITORY/actions/workflows/${workflow##*/}/runs" \
    -f head_sha="$BEFORE_SHA" -f event=pull_request -f status=success \
    --jq .total_count)"
  [[ "$passed" -gt 0 ]]
}

docs_only=false
if only_docs_between HEAD^1 HEAD; then
  docs_only=true
elif [[ -n "${BEFORE_SHA:-}" ]]; then
  git fetch --quiet --depth=1 origin "$BEFORE_SHA"
  if only_docs_between "$BEFORE_SHA" "$HEAD_SHA" && passed_before; then
    docs_only=true
  fi
fi
echo "docs-only=$docs_only"
