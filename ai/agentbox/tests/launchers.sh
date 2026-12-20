#!/usr/bin/env bash
set -euo pipefail

root="$(cd "$(dirname "$0")/../../.." && pwd)"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp/bin" "$tmp/work/project"
cat > "$tmp/bin/docker" <<'EOF'
#!/usr/bin/env bash
printf '%s\0' "$@" >> "$DOCKER_LOG"
case "$*" in
  *" start-dind "*) [ "${DIND_FAILURE:-0}" = 0 ] ;;
esac
EOF
chmod +x "$tmp/bin/docker"
export PATH="$tmp/bin:$PATH" DOCKER_LOG="$tmp/log" TEST_WORKSPACE="$tmp/work"
export AGENTBOX_WORKSPACE="$tmp/work/project"
source "$root/ai/agentbox/env.sh"

check() {
  local expected="$1"
  python3 - "$DOCKER_LOG" "$expected" <<'PY'
import sys
args = open(sys.argv[1], "rb").read().decode().split("\0")[:-1]
assert sys.argv[2] in " ".join(args), args
PY
}

opencode --version
check "exec -T -w /home/agentbox/workspace agentbox opencode --version"
: > "$DOCKER_LOG"
agentbox git status
check "exec -T -w /home/agentbox/workspace agentbox git status"
: > "$DOCKER_LOG"
opencode-run --version
check "agentbox start-dind opencode --version"
check "-f ai/agentbox/compose.dind.yaml run"
check "$AGENTBOX_WORKSPACE:/home/agentbox/workspace"
: > "$DOCKER_LOG"
agentbox-run git status
check "agentbox start-dind git status"
: > "$DOCKER_LOG"
DIND_FAILURE=1 agentbox-run true && { echo "Docker startup failure ignored" >&2; exit 1; }
if command -v zsh >/dev/null 2>&1; then
  : > "$DOCKER_LOG"
  zsh -c 'source "$1/ai/agentbox/env.sh"; opencode --version' -- "$root"
  check "exec -T -w /home/agentbox/workspace agentbox opencode --version"
fi
echo "launcher tests passed"
