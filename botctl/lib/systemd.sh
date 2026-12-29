bot_exists() {
  local bot="$1"
  [[ -n "${BOT_UNITS[$bot]:-}" ]]
}

bot_resolve_unit() {
  local target="$1"
  if [[ "$target" == "backup" ]]; then
    printf '%s' "$BACKUP_SERVICE"
  elif bot_exists "$target"; then
    printf '%s' "${BOT_UNITS[$target]}"
  else
    return 1
  fi
}

bot_status() {
  local bot="$1"
  local unit="${BOT_UNITS[$bot]}"
  local key val active="desconocido" sub="n/a" pid="0" restarts="0"
  while IFS='=' read -r key val; do
    case "$key" in
      ActiveState) active="$val" ;;
      SubState) sub="$val" ;;
      MainPID) pid="$val" ;;
      NRestarts) restarts="$val" ;;
    esac
  done < <(ssh_run "systemctl show $unit -p ActiveState -p SubState -p MainPID -p NRestarts")
  printf '%-10s | %-24s | %-8s (%s) | PID: %-6s | Reinicios: %s\n' \
    "$bot" "$unit" "$active" "$sub" "$pid" "$restarts"
}

bot_backup_status() {
  local key val result="n/a" last_run="n/a" timer_state="inactivo" next_run="n/a"
  while IFS='=' read -r key val; do
    case "$key" in
      Result) result="$val" ;;
      ExecMainStartTimestamp) if [[ -n "$val" ]]; then last_run="$val"; fi ;;
    esac
  done < <(ssh_run "systemctl show $BACKUP_SERVICE -p Result -p ExecMainStartTimestamp")
  while IFS='=' read -r key val; do
    case "$key" in
      ActiveState) timer_state="$val" ;;
      NextElapseUSecRealtime) if [[ -n "$val" ]]; then next_run="$val"; fi ;;
    esac
  done < <(ssh_run "systemctl show $BACKUP_TIMER -p ActiveState -p NextElapseUSecRealtime")
  printf '%-10s | %-24s | resultado: %-8s | timer: %-8s | prox: %s (ult: %s)\n' \
    "backup" "$BACKUP_SERVICE" "$result" "$timer_state" "$next_run" "$last_run"
}

bot_action() {
  local bot="$1"
  local action="$2"
  local unit="${BOT_UNITS[$bot]}"
  printf '==> Ejecutando %s en %s (%s)...\n' "$action" "$bot" "$unit"
  ssh_run_tty "sudo systemctl $action $unit"
  bot_status "$bot"
}

bot_backup_run() {
  printf '==> Lanzando respaldo manual (%s)...\n' "$BACKUP_SERVICE"
  ssh_run_tty "sudo systemctl start $BACKUP_SERVICE"
  bot_backup_status
  printf '\n--- Ultimos 8 registros de respaldo ---\n'
  ssh_run "journalctl -u $BACKUP_SERVICE -n 8 --no-pager || true"
}

bot_diagnose() {
  local bot="$1"
  local unit="${BOT_UNITS[$bot]}"
  printf '\n=== Diagnostico: %s (%s) ===\n' "$bot" "$unit"
  ssh_run "systemctl show $unit -p ActiveState -p SubState -p MainPID -p MemoryCurrent -p NRestarts -p ActiveEnterTimestamp"
  printf '\n--- Errores recientes (24h) ---\n'
  ssh_run "journalctl -u $unit -p err --since '24 hours ago' -n 5 --no-pager || true"
  printf '\n--- Ultimos 12 registros ---\n'
  ssh_run "journalctl -u $unit -n 12 --no-pager || true"
}

bot_backup_diagnose() {
  printf '\n=== Diagnostico: backup (%s / %s) ===\n' "$BACKUP_SERVICE" "$BACKUP_TIMER"
  ssh_run "systemctl show $BACKUP_SERVICE -p Result -p ExecMainStatus -p ExecMainStartTimestamp -p ExecMainExitTimestamp"
  printf '\n--- Programacion del timer ---\n'
  ssh_run "systemctl list-timers $BACKUP_TIMER --no-pager || true"
  printf '\n--- Errores recientes (24h) ---\n'
  ssh_run "journalctl -u $BACKUP_SERVICE -p err --since '24 hours ago' -n 5 --no-pager || true"
  printf '\n--- Ultimos 12 registros ---\n'
  ssh_run "journalctl -u $BACKUP_SERVICE -n 12 --no-pager || true"
}

bot_logs() {
  local target="$1"
  local lines="${2:-40}"
  local unit
  unit="$(bot_resolve_unit "$target")"
  ssh_run_tty "journalctl -u $unit -n $lines -f"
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
    printf 'Error: servicio desconocido "%s". Opciones: %s | all\n' "$target" "${BOT_ORDER[*]}" >&2
    return 1
  fi
  "$callback" "$target" "$@"
}
