ui_require_connection() {
  if ! ssh_check_host; then
    printf 'Error: no se pudo conectar con "%s". Revisa Tailscale y SSH.\n' "$BOTCTL_HOST" >&2
    return 1
  fi
}

ui_usage() {
  cat <<EOF
Uso: botctl [comando] [servicio|backup|all]

Comandos:
  status   [servicio|backup|all]   Estado resumido (por defecto: all)
  diagnose [servicio|backup|all]   Propiedades systemd, errores 24h y logs (por defecto: all)
  restart  <servicio|all>          Reinicia uno o todos los servicios
  start    <servicio|all>          Inicia uno o todos los servicios
  stop     <servicio|all>          Detiene uno o todos los servicios
  backup                           Ejecuta un respaldo manual de discipline_bot
  logs     <servicio|backup> [N]   Sigue logs en vivo (por defecto: 40 lineas)
  menu                             Abre el menu interactivo (por defecto sin argumentos)

Servicios: ${BOT_ORDER[*]} | Respaldo: backup
EOF
}

ui_run_status() {
  local target="${1:-all}"
  if [[ "$target" == "backup" ]]; then
    bot_backup_status
    return 0
  fi
  bot_dispatch_target "$target" bot_status
  if [[ "$target" == "all" ]]; then
    bot_backup_status
  fi
}

ui_run_diagnose() {
  local target="${1:-all}"
  if [[ "$target" == "backup" ]]; then
    bot_backup_diagnose
    return 0
  fi
  bot_dispatch_target "$target" bot_diagnose
  if [[ "$target" == "all" ]]; then
    bot_backup_diagnose
  fi
}

ui_run_cli() {
  local cmd="${1:-menu}"
  local target="${2:-}"
  case "$cmd" in
  menu)
    ui_menu
    ;;
  status)
    ui_require_connection
    ui_run_status "${target:-all}"
    ;;
  diagnose)
    ui_require_connection
    ui_run_diagnose "${target:-all}"
    ;;
  restart | start | stop)
    if [[ -z "$target" ]]; then
      ui_usage
      return 1
    fi
    ui_require_connection
    bot_dispatch_target "$target" bot_action "$cmd"
    ;;
  backup)
    ui_require_connection
    bot_backup_run
    ;;
  logs)
    if [[ -z "$target" ]] || ! bot_resolve_unit "$target" >/dev/null; then
      printf 'Uso: botctl logs <%s|backup> [lineas]\n' "${BOT_ORDER[*]}" >&2
      return 1
    fi
    ui_require_connection
    bot_logs "$target" "${3:-40}"
    ;;
  -h | --help | help)
    ui_usage
    ;;
  *)
    printf 'Error: comando desconocido "%s".\n' "$cmd" >&2
    ui_usage
    return 1
    ;;
  esac
}

ui_pick_target() {
  local allow_all="$1"
  local allow_backup="$2"
  local -a options=("${BOT_ORDER[@]}")
  if [[ "$allow_backup" == "true" ]]; then
    options+=(backup)
  fi
  if [[ "$allow_all" == "true" ]]; then
    options+=(all)
  fi
  local i=1 item choice
  printf '\nSelecciona objetivo:' >&2
  for item in "${options[@]}"; do
    printf '  %d) %s' "$i" "$item" >&2
    i=$((i + 1))
  done
  printf '\n> ' >&2
  read -r choice
  if [[ "$choice" =~ ^[0-9]+$ ]] && ((choice >= 1 && choice <= ${#options[@]})); then
    printf '%s' "${options[$((choice - 1))]}"
    return 0
  fi
  return 1
}

ui_menu() {
  local opt target
  while true; do
    clear
    printf '=== GESTION DE SERVICIOS (%s) ===\n' "$BOTCTL_HOST"
    printf '1) Estado general (todos + backup)\n'
    printf '2) Diagnosticar servicio / backup / todos\n'
    printf '3) Reiniciar servicio / todos\n'
    printf '4) Iniciar servicio / todos\n'
    printf '5) Detener servicio / todos\n'
    printf '6) Ejecutar respaldo manual (discipline-backup)\n'
    printf '7) Ver logs en vivo (Ctrl+C para volver)\n'
    printf '0) Salir\n'
    read -rp 'Opcion: ' opt
    case "$opt" in
    1) ui_require_connection && ui_run_status "all" || true ;;
    2) target="$(ui_pick_target true true)" && ui_require_connection && ui_run_diagnose "$target" || true ;;
    3) target="$(ui_pick_target true false)" && ui_require_connection && bot_dispatch_target "$target" bot_action "restart" || true ;;
    4) target="$(ui_pick_target true false)" && ui_require_connection && bot_dispatch_target "$target" bot_action "start" || true ;;
    5) target="$(ui_pick_target true false)" && ui_require_connection && bot_dispatch_target "$target" bot_action "stop" || true ;;
    6) ui_require_connection && bot_backup_run || true ;;
    7) target="$(ui_pick_target false true)" && ui_require_connection && bot_logs "$target" 40 || true ;;
    0) return 0 ;;
    *) printf 'Opcion invalida.\n' ;;
    esac
    read -rp $'\nPresiona Enter para continuar...' _
  done
}
