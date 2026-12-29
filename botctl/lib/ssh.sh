ssh_build_args() {
  local -n _out=$1
  _out=(-o "ConnectTimeout=${BOTCTL_SSH_TIMEOUT}" -o "ServerAliveInterval=5")
  if [[ -f "$BOTCTL_SSH_KEY" ]]; then
    _out+=(-i "$BOTCTL_SSH_KEY" -o "IdentitiesOnly=yes")
  fi
}

ssh_check_host() {
  local -a args
  ssh_build_args args
  ssh "${args[@]}" -o "BatchMode=yes" "$BOTCTL_HOST" "true" >/dev/null 2>&1
}

ssh_run() {
  local remote_cmd="$1"
  local -a args
  ssh_build_args args
  ssh "${args[@]}" "$BOTCTL_HOST" "$remote_cmd"
}

ssh_run_tty() {
  local remote_cmd="$1"
  local -a args
  ssh_build_args args
  ssh -t "${args[@]}" "$BOTCTL_HOST" "$remote_cmd"
}
