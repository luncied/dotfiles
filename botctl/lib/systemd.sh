bot_exists() {
  local bot="$1"
  [[ -n "${BOT_UNITS[$bot]:-}" ]]
}

bot_systemctl_cmd() {
  local scope="$1"
  local privileged="$2"
  if [[ "$scope" == "user" ]]; then
    printf '%s' "systemctl --user"
  elif [[ "$privileged" == "true" ]]; then
    printf '%s' "sudo systemctl"
  else
    printf '%s' "systemctl"
  fi
}

bot_journal_cmd() {
  local scope="$1"
  local unit="$2"
  if [[ "$scope" == "user" ]]; then
    printf 'journalctl --user -u %q' "$unit"
  else
    printf 'journalctl -u %q' "$unit"
  fi
}

bot_status() {
  local bot="$1"
  local unit="${BOT_UNITS[$bot]}"
  local scope="${BOT_SCOPES[$bot]}"
  local ctl key val
  local active="desconocido" sub="n/a" pid="0" restarts="0"
  ctl="$(bot_systemctl_cmd "$scope" "false")"
  while IFS='=' read -r key val; do
    case "$key" in
    ActiveState) active="$val" ;;
    SubState) sub="$val" ;;
    MainPID) pid="$val" ;;
    NRestarts) restarts="$val" ;;
    esac
  done < <(ssh_run "$ctl show $unit -p ActiveState -p SubState -p MainPID -p NRestarts")
  printf '%-8s | %-22s | %-8s (%s) | PID: %-6s | Reinicios: %s\n' \
    "$bot" "$unit" "$active" "$sub" "$pid" "$restarts"
}

bot_action() {
  local bot="$1"
  local action="$2"
  local unit="${BOT_UNITS[$bot]}"
  local scope="${BOT_SCOPES[$bot]}"
  local ctl
  ctl="$(bot_systemctl_cmd "$scope" "true")"
  printf '==> Ejecutando %s en %s (%s)...\n' "$action" "$bot" "$unit"
  ssh_run_tty "$ctl $action $unit"
  bot_status "$bot"
}

bot_diagnose() {
  local bot="$1"
  local unit="${BOT_UNITS[$bot]}"
  local scope="${BOT_SCOPES[$bot]}"
  local ctl jctl
  ctl="$(bot_systemctl_cmd "$scope" "false")"
  jctl="$(bot_journal_cmd "$scope" "$unit")"
  printf '\n=== Diagnostico: %s (%s | %s) ===\n' "$bot" "$unit" "$scope"
  ssh_run "$ctl show $unit -p ActiveState -p SubState -p MainPID -p MemoryCurrent -p NRestarts -p ActiveEnterTimestamp"
  printf '\n--- Errores recientes (24h) ---\n'
  ssh_run "$jctl -p err --since '24 hours ago' -n 5 --no-pager || true"
  printf '\n--- Ultimos 12 registros ---\n'
  ssh_run "$jctl -n 12 --no-pager || true"
}

bot_logs() {
  local bot="$1"
  local lines="${2:-40}"
  local unit="${BOT_UNITS[$bot]}"
  local scope="${BOT_SCOPES[$bot]}"
  local jctl
  jctl="$(bot_journal_cmd "$scope" "$unit")"
  ssh_run_tty "$jctl -n $lines -f"
}

bot_dispatch_target() {
  local target="$1"
  local callback="$2"
  shift 2
  if [[ "$target" == "all" ]]; then
    local bot
    for bot in "${BOT_ORDER[@]}"; do
      "$callback" "$bot" "$@"
    done
    return 0
  fi
  if ! bot_exists "$target"; then
    printf 'Error: bot desconocido "%s". Opciones: %s | all\n' "$target" "${BOT_ORDER[*]}" >&2
    return 1
  fi
  "$callback" "$target" "$@"
}
