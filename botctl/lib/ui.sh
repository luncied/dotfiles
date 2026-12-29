ui_require_connection() {
  if ! ssh_check_host; then
    printf 'Error: no se pudo conectar con "%s". Revisa Tailscale y SSH.\n' "$BOTCTL_HOST" >&2
    return 1
  fi
}

ui_usage() {
  cat <<EOF
Uso: botctl [comando] [bot|all]

Comandos:
  status   [bot|all]   Estado resumido (por defecto: all)
  diagnose [bot|all]   Propiedades systemd, errores 24h y logs (por defecto: all)
  restart  <bot|all>   Reinicia uno o todos los bots
  start    <bot|all>   Inicia uno o todos los bots
  stop     <bot|all>   Detiene uno o todos los bots
  logs     <bot> [N]   Sigue logs en vivo de un bot (por defecto: 40 lineas)
  menu                 Abre el menu interactivo (por defecto sin argumentos)

Bots configurados: ${BOT_ORDER[*]}
EOF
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
    bot_dispatch_target "${target:-all}" bot_status
    ;;
  diagnose)
    ui_require_connection
    bot_dispatch_target "${target:-all}" bot_diagnose
    ;;
  restart | start | stop)
    [[ -z "$target" ]] && {
      ui_usage; return 1
    }
    ui_require_connection
    bot_dispatch_target "$target" bot_action "$cmd"
    ;;
  logs)
    if [[ -z "$target" ]] || ! bot_exists "$target"; then
      printf 'Uso: botctl logs <%s> [lineas]\n' "${BOT_ORDER[*]}" >&2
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
  local i=1 bot choice
  printf '\nSelecciona bot:' >&2
  for bot in "${BOT_ORDER[@]}"; do
    printf '  %d) %s' "$i" "$bot" >&2
    i=$((i + 1))
  done
  [[ "$allow_all" == "true" ]] && printf '  %d) todos' "$i" >&2
  printf '\n> ' >&2
  read -r choice
  if [[ "$choice" =~ ^[0-9]+$ ]] && ((choice >= 1 && choice <= ${#BOT_ORDER[@]})); then
    printf '%s' "${BOT_ORDER[$((choice - 1))]}"
    return 0
  fi
  if [[ "$allow_all" == "true" ]] && [[ "$choice" == "$i" ]]; then
    printf 'all'
    return 0
  fi
  return 1
}

ui_menu() {
  local opt target
  while true; do
    clear
    printf '=== GESTION DE BOTS (%s) ===\n' "$BOTCTL_HOST"
    printf '1) Estado general (todos)\n'
    printf '2) Diagnosticar bot / todos\n'
    printf '3) Reiniciar bot / todos\n'
    printf '4) Iniciar bot / todos\n'
    printf '5) Detener bot / todos\n'
    printf '6) Ver logs en vivo (Ctrl+C para volver)\n'
    printf '0) Salir\n'
    read -rp 'Opcion: ' opt
    case "$opt" in
    1) ui_require_connection && bot_dispatch_target "all" bot_status || true ;;
    2) target="$(ui_pick_target true)" && ui_require_connection && bot_dispatch_target "$target" bot_diagnose || true ;;
    3) target="$(ui_pick_target true)" && ui_require_connection && bot_dispatch_target "$target" bot_action "restart" || true ;;
    4) target="$(ui_pick_target true)" && ui_require_connection && bot_dispatch_target "$target" bot_action "start" || true ;;
    5) target="$(ui_pick_target true)" && ui_require_connection && bot_dispatch_target "$target" bot_action "stop" || true ;;
    6) target="$(ui_pick_target false)" && ui_require_connection && bot_logs "$target" 40 || true ;;
    0) return 0 ;;
    *) printf 'Opcion invalida.\n' ;;
    esac
    read -rp $'\nPresiona Enter para continuar...' _
  done
}
