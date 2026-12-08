#!/bin/bash
# W3 r2b: build-scope meta-data binding + residual object-route differentials.
set -u
API=${BUILDKITE_AGENT_ENDPOINT:-https://agent.buildkite.com/v3}
say() { printf 'R2B:%s\n' "$*"; }
code_of() { printf '%s' "$1" | tail -n1; }
body_of() { printf '%s' "$1" | sed '$d' | head -c 240; }
XJOB="${XJOB:-}"; XBUILD="${XBUILD:-}"; SJOB="${SJOB:-}"; SBUILD="${SBUILD:-}"; OJOB="${OJOB:-}"; OBUILD="${OBUILD:-}"
OWN_JOB="$BUILDKITE_JOB_ID"; OWN_BUILD="$BUILDKITE_BUILD_ID"; TOK="$BUILDKITE_AGENT_ACCESS_TOKEN"
SHD=(); [ -n "${BUILDKITE_PIPELINE_SHARD_ID:-}" ] && SHD=(-H "Buildkite-Pipelines-Shard-Id: $BUILDKITE_PIPELINE_SHARD_ID")
api() { local m=$1 p=$2 b=${3:-}
  if [ -n "$b" ]; then curl -s -m 15 -w '\n%{http_code}' -X "$m" -H "Authorization: Token $TOK" -H 'Content-Type: application/json' "${SHD[@]}" -d "$b" "$API/$p" 2>/dev/null
  else curl -s -m 15 -w '\n%{http_code}' -X "$m" -H "Authorization: Token $TOK" "${SHD[@]}" "$API/$p" 2>/dev/null; fi; }
say "identity job=$OWN_JOB build=$OWN_BUILD fixtures XJOB=$XJOB XBUILD=$XBUILD SJOB=$SJOB SBUILD=$SBUILD OJOB=$OJOB OBUILD=$OBUILD"

# Seed a key through the job route (also readable via build scope if build meta-data is aggregated)
r=$(api POST "jobs/$OWN_JOB/data/set" '{"key":"r2b_buildkey","value":"r2b-build-canary"}'); say "S1 seed_own_set code=$(code_of "$r") body=$(body_of "$r")"

getbuild() { # label build
  local l=$1 b=$2
  local r=$(api POST "builds/$b/data/get" '{"key":"r2b_buildkey"}'); say "M1 $l build_get code=$(code_of "$r") body=$(body_of "$r")"
  local r2=$(api POST "builds/$b/data/keys" '{}'); say "M2 $l build_keys code=$(code_of "$r2") body=$(body_of "$r2")"
  local r3=$(api POST "builds/$b/data/exists" '{"key":"r2b_buildkey"}'); say "M3 $l build_exists code=$(code_of "$r3") body=$(body_of "$r3")"
}
getbuild own "$OWN_BUILD"
[ -n "$SBUILD" ] && getbuild samecluster-foreign "$SBUILD"
[ -n "$XBUILD" ] && getbuild crosscluster "$XBUILD"
[ -n "$OBUILD" ] && getbuild crossorg "$OBUILD"
getbuild random 11111111-2222-4333-8444-555555555555

# job-route state ops cross-cluster (write matrix completion)
if [ -n "$XJOB" ]; then
  r=$(api PUT "jobs/$XJOB/start" '{}'); say "N1 crosscluster_start code=$(code_of "$r") body=$(body_of "$r")"
  r=$(api PUT "jobs/$XJOB/finish" '{"exit_status":0}'); say "N2 crosscluster_finish code=$(code_of "$r") body=$(body_of "$r")"
  r=$(api DELETE "jobs/$XJOB/annotations/r2-xj"); say "N3 crosscluster_annotation_delete code=$(code_of "$r") body=$(body_of "$r")"
fi
if [ -n "$SJOB" ]; then
  r=$(api DELETE "jobs/$SJOB/annotations/r2-sj"); say "N4 samecluster_annotation_delete code=$(code_of "$r") body=$(body_of "$r")"
fi
# header combos on build-scope get: does Buildkite-* routing change the build resolution?
if [ -n "$XBUILD" ]; then
  r=$(curl -s -m 15 -w '\n%{http_code}' -X POST -H "Authorization: Token $TOK" -H 'Content-Type: application/json' -H "Buildkite-Organization: strike-lab2" -H "Buildkite-Cluster: c3018093-ad7c-4d1a-8db2-fc7fdd462572" -d '{"key":"r2b_buildkey"}' "$API/builds/$XBUILD/data/get" 2>/dev/null)
  say "O1 hdr_orgC crosscluster_build_get code=$(code_of "$r") body=$(body_of "$r")"
fi
say "DONE"
