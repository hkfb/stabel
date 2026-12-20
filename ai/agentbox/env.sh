# Source this file in Bash or Zsh to define the following launchers:
#
#   agentbox [command ...]  Run a command (default: bash) in the running
#                           agentbox service.
#   opencode [args ...]     Run OpenCode in that same service.
#   agentbox-run [command ...]
#   opencode-run [args ...] Start a temporary privileged agentbox container,
#                           start Docker-in-Docker, then run the command.
#   ham [args ...]          Run HAM in a temporary ham container.
#
# AGENTBOX_WORKSPACE selects the host project directory (default: $PWD).
# Exec launchers use /home/agentbox/workspace in the running service; run
# launchers and HAM mount the selected directory at that same path.
# Configure shared project paths consistently when
# using HAM to manage projects. Temporary agentbox containers require a host
# that permits privileged Docker containers.

if [ -n "${ZSH_VERSION:-}" ]; then
  # shellcheck disable=SC2296
  _agentbox_source=${(%):-%x}
else
  _agentbox_source=${BASH_SOURCE[0]}
fi
_AGENTBOX_ROOT="$(cd -- "$(dirname -- "$_agentbox_source")/../.." && pwd)" || return 1
unset _agentbox_source

# Run a command in a disposable service container with the workspace mounted.
# Arguments: service name followed by the command and its arguments.
_agentbox_run() {
  local workspace="${AGENTBOX_WORKSPACE:-$PWD}"
  local service="$1"
  shift
  (
    cd "$_AGENTBOX_ROOT" || exit 1
    docker compose run --rm --no-deps -v "$workspace:/home/agentbox/workspace" -w /home/agentbox/workspace "$service" "$@"
  )
}

# Execute a command in the running agentbox service's pre-mounted workspace.
_agentbox_exec() {
  (
    cd "$_AGENTBOX_ROOT" || exit 1
    local -a tty_args=()
    [ -t 0 ] || tty_args=(-T)
    docker compose exec "${tty_args[@]}" -w /home/agentbox/workspace agentbox "$@"
  )
}

# Start a privileged temporary agentbox with Docker-in-Docker and run the
# supplied command after the daemon is ready. Mount the selected workspace.
_agentbox_dind_run() {
  local workspace="${AGENTBOX_WORKSPACE:-$PWD}"
  local -a tty_args=() compose_files=(-f compose.yaml)
  [ -t 0 ] || tty_args=(-T)
  if ! workspace="$(cd -- "$workspace" && pwd -P)"; then
    printf 'agentbox: workspace is not a directory\n' >&2
    return 1
  fi
  (
    cd "$_AGENTBOX_ROOT" || exit 1
    if [ -f compose.override.yaml ]; then
      compose_files+=(-f compose.override.yaml)
    elif [ -f compose.override.yml ]; then
      compose_files+=(-f compose.override.yml)
    fi
    compose_files+=(-f ai/agentbox/compose.dind.yaml)
    docker compose "${compose_files[@]}" run --rm --no-deps "${tty_args[@]}" \
      -v "$workspace:/home/agentbox/workspace" -w /home/agentbox/workspace agentbox start-dind "$@"
  )
}

# Run a command in the existing agentbox service; default to an interactive bash.
agentbox() {
  if [ "$#" -eq 0 ]; then
    set -- bash
  fi
  _agentbox_exec "$@"
}

# Run OpenCode in the existing agentbox service, forwarding all arguments.
opencode() {
  _agentbox_exec opencode "$@"
}

# Run a command in a temporary agentbox with Docker-in-Docker; default to bash.
agentbox-run() {
  if [ "$#" -eq 0 ]; then
    set -- bash
  fi
  _agentbox_dind_run "$@"
}

# Run OpenCode in a temporary agentbox with Docker-in-Docker.
opencode-run() {
  _agentbox_dind_run opencode "$@"
}

# Run HAM in a temporary ham service container, forwarding all arguments.
ham() {
  _agentbox_run ham ham "$@"
}
