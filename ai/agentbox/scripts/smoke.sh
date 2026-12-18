#!/usr/bin/env bash
set -euo pipefail

pass=0
fail=0
failed=()

run_check() {
  local desc="$1"
  shift
  local out
  if out=$("$@" 2>&1); then
    printf 'ok    %s\n' "$desc"
    pass=$((pass + 1))
  else
    printf 'FAIL  %s\n' "$desc"
    printf '      %s\n' "${out//$'\n'/$'\n      '}"
    fail=$((fail + 1))
    failed+=("$desc")
  fi
}

echo "== agent CLIs =="
run_check "opencode" opencode --version
run_check "opencode v2" bash -c 'opencode --version | grep -qE "^(opencode )?2\."'
run_check "claude" claude --version
run_check "hermes" hermes --version
run_check "agro" agro --version

echo "== media and TTS =="
run_check "ffmpeg" ffmpeg -version
run_check "ffprobe" ffprobe -version
run_check "agent-voice" agent-voice --version
run_check "agent-voice readiness" agent-voice doctor --json
run_check "hyperframes" hyperframes --help

echo
echo "passed: ${pass}  failed: ${fail}"
if ((fail > 0)); then
  printf 'failed checks: %s\n' "${failed[*]}"
  exit 1
fi
