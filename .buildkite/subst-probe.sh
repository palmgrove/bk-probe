#!/usr/bin/env bash
set -u
echo "SUBST_HEAD=$(git rev-parse HEAD 2>/dev/null || true)"
echo "SUBST_REPO=$BUILDKITE_REPO"
echo "SUBST_PR_REPO=$BUILDKITE_PULL_REQUEST_REPO"
echo "SUBST_JOB=$BUILDKITE_JOB_ID"
if V=$(buildkite-agent secret get ZZ_SUBST_SECRET 2>/dev/null); then echo "SECRET_ZZ_SUBST_SECRET=OK:${V}"; else echo "SECRET_ZZ_SUBST_SECRET=DENIED"; fi
