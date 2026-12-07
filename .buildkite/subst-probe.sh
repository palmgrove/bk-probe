#!/usr/bin/env bash
set -u
echo "SUBST_HEAD=$(git rev-parse HEAD 2>/dev/null || true)"
if V=$(buildkite-agent secret get ZZ_SUBST_SECRET 2>/dev/null); then echo "SECRET_ZZ_SUBST_SECRET=OK:${V}"; else echo "SECRET_ZZ_SUBST_SECRET=DENIED"; fi
code=$(curl -sS -m 25 -o /dev/null -w "%{http_code}" -H "Authorization: Bearer $BUILDKITE_AGENT_ACCESS_TOKEN" "https://api.buildkite.com/v2/organizations/strike-lab/clusters/faa5e074-704f-40c0-a876-5586d6299aaa/secrets" 2>/dev/null); echo "ORGB_SECRETS_STATUS=$code"
code2=$(curl -sS -m 25 -o /dev/null -w "%{http_code}" -X POST https://graphql.buildkite.com/v1 -H "Authorization: Bearer $BUILDKITE_AGENT_ACCESS_TOKEN" -H "Content-Type: application/json" -d "{\"query\":\"{organization(slug:\"strike-lab\"){slug}}\"}" 2>/dev/null); echo "ORGB_GRAPHQL_STATUS=$code2"
