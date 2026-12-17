if [ -n "${ZSH_VERSION:-}" ]; then
  # shellcheck disable=SC2296
  _agentbox_source=${(%):-%x}
else
  _agentbox_source=${BASH_SOURCE[0]}
fi
_AGENTBOX_ROOT="$(cd -- "$(dirname -- "$_agentbox_source")/../.." && pwd)" || return 1
unset _agentbox_source

_agentbox_run() {
  local workspace="${AGENTBOX_WORKSPACE:-$PWD}"
  local service="$1"
  shift
  (
    cd "$_AGENTBOX_ROOT" || exit 1
    docker compose run --rm --no-deps -v "$workspace:/home/agentbox/workspace" -w /home/agentbox/workspace "$service" "$@"
  )
}

agentbox() {
  if [ "$#" -eq 0 ]; then
    set -- bash
  fi
  _agentbox_run agentbox "$@"
}

opencode() {
  _agentbox_run agentbox opencode "$@"
}

ham() {
  _agentbox_run ham ham "$@"
}
