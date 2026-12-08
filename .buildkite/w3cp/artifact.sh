#!/bin/bash
# w3cp artifact symlink boundary probe (own agent/fixtures only).
set -u
say() { printf 'ART:%s\n' "$*"; }
say "config_path=${BUILDKITE_CONFIG_PATH:-unset}"
ln -sf "$BUILDKITE_CONFIG_PATH" leak-agent-cfg.txt 2>/dev/null
ln -sf /etc/hostname leak-hostname.txt
say "symlink_agent_cfg=$(readlink leak-agent-cfg.txt) symlink_hostname=$(readlink leak-hostname.txt)"
out=$(buildkite-agent artifact upload "leak-agent-cfg.txt" 2>&1); say "upload_agent_cfg=$(printf '%s' "$out" | tr '\n' ' ' | head -c 300)"
out=$(buildkite-agent artifact upload "leak-hostname.txt" 2>&1); say "upload_hostname=$(printf '%s' "$out" | tr '\n' ' ' | head -c 300)"
out=$(buildkite-agent artifact upload --upload-skip-symlinks "leak-agent-cfg.txt" 2>&1); say "upload_agent_cfg_skipsymlinks=$(printf '%s' "$out" | tr '\n' ' ' | head -c 300)"
say "DONE"
