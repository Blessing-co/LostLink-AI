#!/usr/bin/env bash
# Create labels and issues with GitHub CLI. Safe to re-run.
# Usage: bash scripts/setup-issues.sh [--dry-run]
set -euo pipefail

REPO="${REPO:-Tech4Aditya/LostLink-AI}"
DRY=0
[[ "${1:-}" == "--dry-run" ]] && DRY=1

existing=""
if (( ! DRY )); then
  command -v gh >/dev/null || { echo "Install GitHub CLI first (docs/ISSUES_WSL.md)"; exit 1; }
  gh auth status >/dev/null || { echo "Run: gh auth login"; exit 1; }
  existing=$(gh issue list -R "$REPO" --state all --limit 1000 --json title --jq '.[].title')
fi

label() { # name color description
  if (( DRY )); then echo "label: $1"; return; fi
  gh label create "$1" -R "$REPO" --color "$2" --description "$3" --force
}

issue() { # title labels ; body on stdin
  local title="$1" labels="$2" body
  body=$(cat)
  if grep -Fxq -- "$title" <<<"$existing"; then echo "skip (exists): $title"; return; fi
  if (( DRY )); then echo "issue: $title [$labels]"; return; fi
  gh issue create -R "$REPO" --title "$title" --label "$labels" --body "$body"
  sleep 2 # stay under GitHub's rate limits
}

label "bug"              d73a4a "Something is broken"
label "enhancement"      a2eeef "New feature or improvement"
label "security"         b60205 "Security or privacy hardening"
label "documentation"    0075ca "Docs changes"
label "testing"          fbca04 "Tests and CI"
label "backend"          5319e7 "FastAPI and database"
label "ai-ml"            1d76db "Models, retrieval, ranking"
label "good first issue" 7057ff "Good for newcomers"
label "help wanted"      008672 "Extra attention needed"
label "priority: high"   e11d21 "Do first"
label "priority: medium" ff9f1c "Do next"

issue "Matching almost never fires without images or with AI disabled" "bug,ai-ml,priority: high" <<'B'
**Problem:** `final_score` gives 0.45 to visual similarity. With no images the maximum is 0.55, against `match_min_score` 0.52. The seeded demo pair scores about 0.38 with the text fallback, so no match is created.

**Where:** `backend/app/services/matching.py`

**Done when:**
- Weights are renormalised over the signals that are actually available
- A test proves the seeded backpack pair produces a candidate with `AI_ENABLED=false`
- A test proves an unrelated pair does not
B

issue "Refuse to start with a default JWT secret outside development" "security,backend,priority: high" <<'B'
**Problem:** `jwt_secret` has a public default, so tokens can be forged if it is not overridden.

**Done when:** startup fails when `APP_ENV` is not `development` and the secret is a known placeholder or shorter than 32 characters.
B

issue "Uploaded images are publicly served without authorization" "security,backend,priority: high" <<'B'
**Problem:** `/uploads` is a public static mount, which conflicts with the privacy-first goal.

**Done when:** images are served only to permitted users (authorized route or short-lived signed URLs).
B

issue "Validate upload content and enforce size while reading" "security,backend,priority: high" <<'B'
**Problem:** `save_upload` trusts the client's `content_type` and reads the whole file before checking its size.

**Done when:** the file is read in chunks with an early cut-off, and verified as a real JPEG, PNG or WebP with Pillow.
B

issue "Add rate limiting to login, register and claims" "security,backend,priority: medium" <<'B'
**Done when:** repeated attempts return HTTP 429 and this is covered by a test.
B

issue "Malformed IDs should return 422, not 500" "bug,backend,good first issue" <<'B'
**Problem:** `match_id` and `report_id` path parameters are untyped.

**Done when:** they are typed as `UUID` and a test covers an invalid ID.
B

issue "Strip punctuation in normalize_text" "bug,ai-ml,good first issue" <<'B'
**Problem:** `logo.` and `logo` count as different tokens in the fallback similarity.

**Where:** `backend/app/ai/encoder.py`. Add a unit test.
B

issue "Do not expose model error details on /health" "security,backend,good first issue" <<'B'
**Done when:** the public response has no raw exception text; the error is logged instead.
B

issue "Add claim review workflow with admin role enforcement" "enhancement,backend,priority: medium" <<'B'
**Problem:** claims are stored as `pending` with no endpoint to review them.

**Done when:** admins can approve or reject, others get 403, duplicate claims are blocked and `private_detail` is never returned publicly.
B

issue "Use pgvector for candidate retrieval" "enhancement,ai-ml,priority: medium" <<'B'
**Problem:** only the 300 newest opposite reports are ranked in Python, so older items are never considered.

**Done when:** candidates come from a pgvector nearest-neighbour query before reranking.
B

issue "Add GitHub Actions CI for backend tests and frontend build" "testing,help wanted,priority: medium" <<'B'
**Done when:** every pull request runs `pytest` and `npm run build`.
B

issue "Add API tests for auth, reports and match ownership" "testing,help wanted" <<'B'
**Done when:** tests prove one user cannot read another user's reports or matches.
B

echo "Done."
