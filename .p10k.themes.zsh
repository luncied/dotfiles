# === Selector multipaleta P10k (Termux / proot / Linux / macOS) ===
# El tema activo se guarda localmente en ~/.p10k.theme.local (no ensucia git).

typeset -g _P10K_THEME_STATE="$HOME/.p10k.theme.local"

tema() {
  local pick=""
  case "$1" in
    base|default|reset)             pick="base" ;;
    mocha|catppuccin-mocha)         pick="mocha" ;;
    macchiato|catppuccin-macchiato) pick="macchiato" ;;
    frappe|catppuccin-frappe)       pick="frappe" ;;
    latte|catppuccin-latte)         pick="latte" ;;
    tokyonight|tokyo)               pick="tokyonight" ;;
    moonlit|moonlit-graphite)       pick="moonlit" ;;
    tomorrownight|tomorrow-night)   pick="tomorrownight" ;;
    grafito|hielo|abisal|coral|bosque|carmesi|cobre|amatista|monocromo|lima)
      pick="$1" ;;
    *)
      local current="base"
      [[ -f "$_P10K_THEME_STATE" ]] && current="$(< "$_P10K_THEME_STATE")"
      echo "Tema actual: $current"
      echo "Catppuccin : mocha | macchiato | frappe | latte"
      echo "Clásicos   : tokyonight | moonlit | tomorrownight"
      echo "Turquesa   : grafito | hielo | abisal | coral"
      echo "Otros      : bosque | carmesi | cobre | amatista | monocromo | lima"
      echo "Original   : base (restaura ~/.p10k.zsh sin overrides)"
      echo "Uso: tema <nombre>"
      return 0 ;;
  esac

  printf '%s\n' "$pick" > "$_P10K_THEME_STATE"
  if [[ "$pick" == "base" ]]; then
    [[ -f "$HOME/.p10k.zsh" ]] && source "$HOME/.p10k.zsh"
    (( ! $+functions[p10k] )) || p10k reload
  else
    P10K_THEME_PICK="$pick" source "$HOME/.p10k.themes.zsh"
  fi
}

_t_pick="${P10K_THEME_PICK:-}"
unset P10K_THEME_PICK

if [[ -z "$_t_pick" ]]; then
  if [[ -f "$_P10K_THEME_STATE" ]]; then
    _t_pick="$(< "$_P10K_THEME_STATE")"
  elif [[ -n "${TERMUX_VERSION:-}" ]]; then
    _t_pick="grafito"
  else
    _t_pick="base"
  fi
fi

# Si está en "base", conserva tu ~/.p10k.zsh intacto (solo ajusta icono en Termux)
if [[ "$_t_pick" == "base" ]]; then
  [[ -n "${TERMUX_VERSION:-}" ]] && typeset -g POWERLEVEL9K_OS_ICON_CONTENT_EXPANSION=''
  unset _t_pick
  return 0
fi

case "$_t_pick" in
  mocha)
    _os_bg='#1e1e2e'; _os_fg='#cba6f7'
    _dir_bg='#89b4fa'; _dir_fg='#11111b'; _dir_short='#313244'
    _vcs_bg='#1e1e2e'; _vcs_mod_bg='#262637'; _vcs_icon='#cba6f7'
    typeset -g _T_GIT_CLEAN='#a6e3a1' _T_GIT_MOD='#f9e2af' _T_GIT_UNTRK='#89dceb' _T_GIT_CONF='#f38ba8' _T_GIT_META='#6c7086'
    _st_ok_bg='#313244'; _st_ok_fg='#a6e3a1'
    _st_err_bg='#f38ba8'; _st_err_fg='#11111b'
    _exec_bg='#181825'; _exec_fg='#fab387'
    _time_bg='#1e1e2e'; _time_fg='#cdd6f4'
    _char_ok='#cba6f7'; _char_err='#f38ba8'
    ;;
  macchiato)
    _os_bg='#24273a'; _os_fg='#8bd5ca'
    _dir_bg='#c6a0f6'; _dir_fg='#181926'; _dir_short='#494d64'
    _vcs_bg='#24273a'; _vcs_mod_bg='#2c3047'; _vcs_icon='#8bd5ca'
    typeset -g _T_GIT_CLEAN='#a6da95' _T_GIT_MOD='#eed49f' _T_GIT_UNTRK='#8aadf4' _T_GIT_CONF='#ed8796' _T_GIT_META='#6e738d'
    _st_ok_bg='#363a4f'; _st_ok_fg='#a6da95'
    _st_err_bg='#ed8796'; _st_err_fg='#181926'
    _exec_bg='#1e2030'; _exec_fg='#f5a97f'
    _time_bg='#24273a'; _time_fg='#cad3f5'
    _char_ok='#c6a0f6'; _char_err='#ed8796'
    ;;
  frappe)
    _os_bg='#303446'; _os_fg='#8caaee'
    _dir_bg='#81c8be'; _dir_fg='#232634'; _dir_short='#414559'
    _vcs_bg='#303446'; _vcs_mod_bg='#383d52'; _vcs_icon='#ca9ee6'
    typeset -g _T_GIT_CLEAN='#a6d189' _T_GIT_MOD='#e5c890' _T_GIT_UNTRK='#85c1dc' _T_GIT_CONF='#e78284' _T_GIT_META='#737994'
    _st_ok_bg='#414559'; _st_ok_fg='#a6d189'
    _st_err_bg='#e78284'; _st_err_fg='#232634'
    _exec_bg='#292c3c'; _exec_fg='#ef9f76'
    _time_bg='#303446'; _time_fg='#c6d0f5'
    _char_ok='#81c8be'; _char_err='#e78284'
    ;;
  latte)
    _os_bg='#dce0e8'; _os_fg='#8839ef'
    _dir_bg='#1e66f5'; _dir_fg='#eff1f5'; _dir_short='#ccd0da'
    _vcs_bg='#dce0e8'; _vcs_mod_bg='#ccd0da'; _vcs_icon='#8839ef'
    typeset -g _T_GIT_CLEAN='#179299' _T_GIT_MOD='#df8e1d' _T_GIT_UNTRK='#4c4f69' _T_GIT_CONF='#d20f39' _T_GIT_META='#6c6f85'
    _st_ok_bg='#40a02b'; _st_ok_fg='#eff1f5'
    _st_err_bg='#d20f39'; _st_err_fg='#eff1f5'
    _exec_bg='#e6e9ef'; _exec_fg='#4c4f69'
    _time_bg='#dce0e8'; _time_fg='#4c4f69'
    _char_ok='#1e66f5'; _char_err='#d20f39'
    ;;
  tokyonight)
    _os_bg='#1a1b26'; _os_fg='#7dcfff'
    _dir_bg='#7aa2f7'; _dir_fg='#15161e'; _dir_short='#293961'
    _vcs_bg='#1a1b26'; _vcs_mod_bg='#24283b'; _vcs_icon='#bb9af7'
    typeset -g _T_GIT_CLEAN='#7dcfff' _T_GIT_MOD='#e0af68' _T_GIT_UNTRK='#c0caf5' _T_GIT_CONF='#f7768e' _T_GIT_META='#565f89'
    _st_ok_bg='#24283b'; _st_ok_fg='#9ece6a'
    _st_err_bg='#f7768e'; _st_err_fg='#15161e'
    _exec_bg='#1f2335'; _exec_fg='#bb9af7'
    _time_bg='#1a1b26'; _time_fg='#7aa2f7'
    _char_ok='#7dcfff'; _char_err='#f7768e'
    ;;
  moonlit)
    _os_bg='#1c1e26'; _os_fg='#a9b7d0'
    _dir_bg='#8896b3'; _dir_fg='#12141a'; _dir_short='#2d3340'
    _vcs_bg='#1c1e26'; _vcs_mod_bg='#252834'; _vcs_icon='#b8c4db'
    typeset -g _T_GIT_CLEAN='#c9d4e8' _T_GIT_MOD='#d4b88c' _T_GIT_UNTRK='#8896b3' _T_GIT_CONF='#d9777f' _T_GIT_META='#636b7d'
    _st_ok_bg='#2d3240'; _st_ok_fg='#a9c5d9'
    _st_err_bg='#d9777f'; _st_err_fg='#12141a'
    _exec_bg='#1c1e26'; _exec_fg='#8f9bb3'
    _time_bg='#1c1e26'; _time_fg='#c9d4e8'
    _char_ok='#a9b7d0'; _char_err='#d9777f'
    ;;
  tomorrownight)
    _os_bg='#1d1f21'; _os_fg='#8abeb7'
    _dir_bg='#81a2be'; _dir_fg='#1d1f21'; _dir_short='#2f404f'
    _vcs_bg='#282a2e'; _vcs_mod_bg='#373b41'; _vcs_icon='#b294bb'
    typeset -g _T_GIT_CLEAN='#b5bd68' _T_GIT_MOD='#f0c674' _T_GIT_UNTRK='#de935f' _T_GIT_CONF='#cc6666' _T_GIT_META='#969896'
    _st_ok_bg='#373b41'; _st_ok_fg='#b5bd68'
    _st_err_bg='#cc6666'; _st_err_fg='#1d1f21'
    _exec_bg='#282a2e'; _exec_fg='#c5c8c6'
    _time_bg='#282a2e'; _time_fg='#8abeb7'
    _char_ok='#81a2be'; _char_err='#cc6666'
    ;;
  hielo)
    _os_bg='#182328'; _os_fg='#9be3de'
    _dir_bg='#68b0ab'; _dir_fg='#0f191c'; _dir_short='#1f3d42'
    _vcs_bg='#182328'; _vcs_mod_bg='#1f2e35'; _vcs_icon='#9be3de'
    typeset -g _T_GIT_CLEAN='#c8f2ef' _T_GIT_MOD='#72c7c2' _T_GIT_UNTRK='#a5d8e6' _T_GIT_CONF='#f28b82' _T_GIT_META='#6b8b94'
    _st_ok_bg='#9be3de'; _st_ok_fg='#0f191c'
    _st_err_bg='#f28b82'; _st_err_fg='#0f191c'
    _exec_bg='#22353d'; _exec_fg='#c8f2ef'
    _time_bg='#182328'; _time_fg='#9be3de'
    _char_ok='#9be3de'; _char_err='#f28b82'
    ;;
  abisal)
    _os_bg='#141e30'; _os_fg='#72c7c2'
    _dir_bg='#68b0ab'; _dir_fg='#0d1624'; _dir_short='#1d3b42'
    _vcs_bg='#141e30'; _vcs_mod_bg='#1b2942'; _vcs_icon='#72c7c2'
    typeset -g _T_GIT_CLEAN='#89dceb' _T_GIT_MOD='#72c7c2' _T_GIT_UNTRK='#a6c8ff' _T_GIT_CONF='#f38ba8' _T_GIT_META='#6c7f99'
    _st_ok_bg='#2c4263'; _st_ok_fg='#9be3de'
    _st_err_bg='#f38ba8'; _st_err_fg='#0d1624'
    _exec_bg='#1f304a'; _exec_fg='#c2d8f2'
    _time_bg='#141e30'; _time_fg='#89dceb'
    _char_ok='#72c7c2'; _char_err='#f38ba8'
    ;;
  coral)
    _os_bg='#1f2529'; _os_fg='#72c7c2'
    _dir_bg='#e29578'; _dir_fg='#171412'; _dir_short='#5e3426'
    _vcs_bg='#1f2529'; _vcs_mod_bg='#283036'; _vcs_icon='#72c7c2'
    typeset -g _T_GIT_CLEAN='#72c7c2' _T_GIT_MOD='#f4b89c' _T_GIT_UNTRK='#e29578' _T_GIT_CONF='#ef6f6c' _T_GIT_META='#829299'
    _st_ok_bg='#68b0ab'; _st_ok_fg='#111619'
    _st_err_bg='#ef6f6c'; _st_err_fg='#171412'
    _exec_bg='#283036'; _exec_fg='#f4b89c'
    _time_bg='#1f2529'; _time_fg='#72c7c2'
    _char_ok='#e29578'; _char_err='#ef6f6c'
    ;;
  bosque)
    _os_bg='#1a2421'; _os_fg='#78c2a4'
    _dir_bg='#5ea88a'; _dir_fg='#0e1714'; _dir_short='#1d3b30'
    _vcs_bg='#1a2421'; _vcs_mod_bg='#22302b'; _vcs_icon='#78c2a4'
    typeset -g _T_GIT_CLEAN='#78c2a4' _T_GIT_MOD='#e5c07b' _T_GIT_UNTRK='#c7dbd2' _T_GIT_CONF='#e06c75' _T_GIT_META='#6e857c'
    _st_ok_bg='#2a3d36'; _st_ok_fg='#78c2a4'
    _st_err_bg='#e06c75'; _st_err_fg='#0e1714'
    _exec_bg='#1a2421'; _exec_fg='#9eb8ad'
    _time_bg='#1a2421'; _time_fg='#c7dbd2'
    _char_ok='#78c2a4'; _char_err='#e06c75'
    ;;
  carmesi)
    _os_bg='#1e1e22'; _os_fg='#e06c75'
    _dir_bg='#d15c67'; _dir_fg='#141214'; _dir_short='#522127'
    _vcs_bg='#1e1e22'; _vcs_mod_bg='#29262b'; _vcs_icon='#e06c75'
    typeset -g _T_GIT_CLEAN='#d8dee9' _T_GIT_MOD='#e5c07b' _T_GIT_UNTRK='#e06c75' _T_GIT_CONF='#ff5555' _T_GIT_META='#7c7c85'
    _st_ok_bg='#2e2c30'; _st_ok_fg='#d8dee9'
    _st_err_bg='#ff5555'; _st_err_fg='#141214'
    _exec_bg='#1e1e22'; _exec_fg='#b4b4bd'
    _time_bg='#1e1e22'; _time_fg='#e06c75'
    _char_ok='#e06c75'; _char_err='#ff5555'
    ;;
  cobre)
    _os_bg='#1f2024'; _os_fg='#e59866'
    _dir_bg='#d9825b'; _dir_fg='#171412'; _dir_short='#542e1e'
    _vcs_bg='#1f2024'; _vcs_mod_bg='#2a2b30'; _vcs_icon='#e59866'
    typeset -g _T_GIT_CLEAN='#72c7c2' _T_GIT_MOD='#f0b27a' _T_GIT_UNTRK='#d5d8dc' _T_GIT_CONF='#e06c75' _T_GIT_META='#7e828c'
    _st_ok_bg='#2c2f36'; _st_ok_fg='#72c7c2'
    _st_err_bg='#e06c75'; _st_err_fg='#171412'
    _exec_bg='#1f2024'; _exec_fg='#c2c5cc'
    _time_bg='#1f2024'; _time_fg='#e59866'
    _char_ok='#e59866'; _char_err='#e06c75'
    ;;
  amatista)
    _os_bg='#1f1d29'; _os_fg='#c4b5fd'
    _dir_bg='#a78bfa'; _dir_fg='#15121f'; _dir_short='#3b2d63'
    _vcs_bg='#1f1d29'; _vcs_mod_bg='#2a2738'; _vcs_icon='#c4b5fd'
    typeset -g _T_GIT_CLEAN='#5eead4' _T_GIT_MOD='#f5c2e7' _T_GIT_UNTRK='#ddd6fe' _T_GIT_CONF='#f38ba8' _T_GIT_META='#7e7894'
    _st_ok_bg='#2e2a40'; _st_ok_fg='#5eead4'
    _st_err_bg='#f38ba8'; _st_err_fg='#15121f'
    _exec_bg='#1f1d29'; _exec_fg='#b9b3cc'
    _time_bg='#1f1d29'; _time_fg='#c4b5fd'
    _char_ok='#c4b5fd'; _char_err='#f38ba8'
    ;;
  monocromo)
    _os_bg='#1c1c1e'; _os_fg='#f4f4f5'
    _dir_bg='#d4d4d8'; _dir_fg='#121214'; _dir_short='#52525b'
    _vcs_bg='#1c1c1e'; _vcs_mod_bg='#27272a'; _vcs_icon='#e4e4e7'
    typeset -g _T_GIT_CLEAN='#f4f4f5' _T_GIT_MOD='#a1a1aa' _T_GIT_UNTRK='#d4d4d8' _T_GIT_CONF='#e06c75' _T_GIT_META='#71717a'
    _st_ok_bg='#27272a'; _st_ok_fg='#f4f4f5'
    _st_err_bg='#e06c75'; _st_err_fg='#121214'
    _exec_bg='#1c1c1e'; _exec_fg='#a1a1aa'
    _time_bg='#1c1c1e'; _time_fg='#d4d4d8'
    _char_ok='#f4f4f5'; _char_err='#e06c75'
    ;;
  lima)
    _os_bg='#1d211c'; _os_fg='#a3d977'
    _dir_bg='#8ec07c'; _dir_fg='#121711'; _dir_short='#2c4226'
    _vcs_bg='#1d211c'; _vcs_mod_bg='#262c24'; _vcs_icon='#a3d977'
    typeset -g _T_GIT_CLEAN='#a3d977' _T_GIT_MOD='#e5c07b' _T_GIT_UNTRK='#d5e3cb' _T_GIT_CONF='#e06c75' _T_GIT_META='#778273'
    _st_ok_bg='#2b3329'; _st_ok_fg='#a3d977'
    _st_err_bg='#e06c75'; _st_err_fg='#121711'
    _exec_bg='#1d211c'; _exec_fg='#b4c4ac'
    _time_bg='#1d211c'; _time_fg='#a3d977'
    _char_ok='#a3d977'; _char_err='#e06c75'
    ;;
  *) # grafito
    _os_bg='#1f2326'; _os_fg='#72c7c2'
    _dir_bg='#68b0ab'; _dir_fg='#111619'; _dir_short='#213b3d'
    _vcs_bg='#1f2326'; _vcs_mod_bg='#262b30'; _vcs_icon='#72c7c2'
    typeset -g _T_GIT_CLEAN='#72c7c2' _T_GIT_MOD='#e5c07b' _T_GIT_UNTRK='#cfd8dc' _T_GIT_CONF='#e06c75' _T_GIT_META='#7f8c8d'
    _st_ok_bg='#2b3136'; _st_ok_fg='#72c7c2'
    _st_err_bg='#e06c75'; _st_err_fg='#111619'
    _exec_bg='#1f2326'; _exec_fg='#a8b5bd'
    _time_bg='#1f2326'; _time_fg='#cfd8dc'
    _char_ok='#72c7c2'; _char_err='#e06c75'
    ;;
esac

# 1. Icono OS (solo fuerza icono Android en Termux)
[[ -n "${TERMUX_VERSION:-}" ]] && typeset -g POWERLEVEL9K_OS_ICON_CONTENT_EXPANSION=''
typeset -g POWERLEVEL9K_OS_ICON_BACKGROUND="$_os_bg"
typeset -g POWERLEVEL9K_OS_ICON_FOREGROUND="$_os_fg"

# 2. Directorio
typeset -g POWERLEVEL9K_DIR_BACKGROUND="$_dir_bg"
typeset -g POWERLEVEL9K_DIR_FOREGROUND="$_dir_fg"
typeset -g POWERLEVEL9K_DIR_SHORTENED_FOREGROUND="$_dir_short"
typeset -g POWERLEVEL9K_DIR_ANCHOR_FOREGROUND="$_dir_fg"
typeset -g POWERLEVEL9K_DIR_VISUAL_IDENTIFIER_COLOR="$_dir_fg"
typeset -g POWERLEVEL9K_DIR_ANCHOR_BOLD=true

# 3. Git / VCS
typeset -g POWERLEVEL9K_VCS_CLEAN_BACKGROUND="$_vcs_bg"
typeset -g POWERLEVEL9K_VCS_MODIFIED_BACKGROUND="$_vcs_mod_bg"
typeset -g POWERLEVEL9K_VCS_UNTRACKED_BACKGROUND="$_vcs_mod_bg"
typeset -g POWERLEVEL9K_VCS_CONFLICTED_BACKGROUND="$_vcs_mod_bg"
typeset -g POWERLEVEL9K_VCS_LOADING_BACKGROUND="$_vcs_bg"
typeset -g POWERLEVEL9K_VCS_VISUAL_IDENTIFIER_COLOR="$_vcs_icon"
typeset -g POWERLEVEL9K_VCS_{CLEAN,MODIFIED,UNTRACKED,CONFLICTED}_VISUAL_IDENTIFIER_COLOR="$_vcs_icon"
typeset -g POWERLEVEL9K_VCS_LOADING_VISUAL_IDENTIFIER_COLOR="$_T_GIT_META"
typeset -g POWERLEVEL9K_VCS_{CLEAN,MODIFIED,UNTRACKED,CONFLICTED}_FOREGROUND="$_T_GIT_CLEAN"

# 4. Status (✓ / ✗)
typeset -g POWERLEVEL9K_STATUS_OK_BACKGROUND="$_st_ok_bg"
typeset -g POWERLEVEL9K_STATUS_OK_FOREGROUND="$_st_ok_fg"
typeset -g POWERLEVEL9K_STATUS_OK_VISUAL_IDENTIFIER_COLOR="$_st_ok_fg"
typeset -g POWERLEVEL9K_STATUS_OK_PIPE_BACKGROUND="$_st_ok_bg"
typeset -g POWERLEVEL9K_STATUS_OK_PIPE_FOREGROUND="$_st_ok_fg"
typeset -g POWERLEVEL9K_STATUS_OK_PIPE_VISUAL_IDENTIFIER_COLOR="$_st_ok_fg"
typeset -g POWERLEVEL9K_STATUS_ERROR_BACKGROUND="$_st_err_bg"
typeset -g POWERLEVEL9K_STATUS_ERROR_FOREGROUND="$_st_err_fg"
typeset -g POWERLEVEL9K_STATUS_ERROR_VISUAL_IDENTIFIER_COLOR="$_st_err_fg"
typeset -g POWERLEVEL9K_STATUS_ERROR_SIGNAL_BACKGROUND="$_st_err_bg"
typeset -g POWERLEVEL9K_STATUS_ERROR_SIGNAL_FOREGROUND="$_st_err_fg"
typeset -g POWERLEVEL9K_STATUS_ERROR_PIPE_BACKGROUND="$_st_err_bg"
typeset -g POWERLEVEL9K_STATUS_ERROR_PIPE_FOREGROUND="$_st_err_fg"

# 5. Tiempo de ejecución (⌛)
typeset -g POWERLEVEL9K_COMMAND_EXECUTION_TIME_BACKGROUND="$_exec_bg"
typeset -g POWERLEVEL9K_COMMAND_EXECUTION_TIME_FOREGROUND="$_exec_fg"
typeset -g POWERLEVEL9K_COMMAND_EXECUTION_TIME_VISUAL_IDENTIFIER_COLOR="$_exec_fg"

# 6. Hora y símbolo del prompt
typeset -g POWERLEVEL9K_TIME_BACKGROUND="$_time_bg"
typeset -g POWERLEVEL9K_TIME_FOREGROUND="$_time_fg"
typeset -g POWERLEVEL9K_TIME_VISUAL_IDENTIFIER_COLOR="$_time_fg"
typeset -g POWERLEVEL9K_PROMPT_CHAR_OK_{VIINS,VICMD,VIVIS,VIOWR}_FOREGROUND="$_char_ok"
typeset -g POWERLEVEL9K_PROMPT_CHAR_ERROR_{VIINS,VICMD,VIVIS,VIOWR}_FOREGROUND="$_char_err"

# 7. Colores de texto dentro de Git
function my_git_formatter() {
  emulate -L zsh
  if [[ -n $P9K_CONTENT ]]; then
    typeset -g my_git_format=$P9K_CONTENT
    return
  fi
  if (( $1 )); then
    local       meta="%F{${_T_GIT_META}}"
    local      clean="%F{${_T_GIT_CLEAN}}"
    local   modified="%F{${_T_GIT_MOD}}"
    local  untracked="%F{${_T_GIT_UNTRK}}"
    local conflicted="%F{${_T_GIT_CONF}}"
  else
    local meta="%F{${_T_GIT_META}}" clean="%F{${_T_GIT_META}}" modified="%F{${_T_GIT_META}}" untracked="%F{${_T_GIT_META}}" conflicted="%F{${_T_GIT_META}}"
  fi

  local res
  if [[ -n $VCS_STATUS_LOCAL_BRANCH ]]; then
    local branch=${(V)VCS_STATUS_LOCAL_BRANCH}
    (( $#branch > 32 )) && branch[13,-13]="…"
    res+="${clean}${(g::)POWERLEVEL9K_VCS_BRANCH_ICON}${branch//\%/%%}"
  fi
  if [[ -n $VCS_STATUS_TAG && -z $VCS_STATUS_LOCAL_BRANCH ]]; then
    local tag=${(V)VCS_STATUS_TAG}
    (( $#tag > 32 )) && tag[13,-13]="…"
    res+="${meta}#${clean}${tag//\%/%%}"
  fi
  [[ -z $VCS_STATUS_LOCAL_BRANCH && -z $VCS_STATUS_TAG ]] && res+="${meta}@${clean}${VCS_STATUS_COMMIT[1,8]}"
  if [[ -n ${VCS_STATUS_REMOTE_BRANCH:#$VCS_STATUS_LOCAL_BRANCH} ]]; then
    res+="${meta}:${clean}${(V)VCS_STATUS_REMOTE_BRANCH//\%/%%}"
  fi
  (( VCS_STATUS_COMMITS_BEHIND )) && res+=" ${clean}⇣${VCS_STATUS_COMMITS_BEHIND}"
  (( VCS_STATUS_COMMITS_AHEAD && !VCS_STATUS_COMMITS_BEHIND )) && res+=" "
  (( VCS_STATUS_COMMITS_AHEAD  )) && res+="${clean}⇡${VCS_STATUS_COMMITS_AHEAD}"
  (( VCS_STATUS_STASHES        )) && res+=" ${clean}*${VCS_STATUS_STASHES}"
  [[ -n $VCS_STATUS_ACTION     ]] && res+=" ${conflicted}${VCS_STATUS_ACTION}"
  (( VCS_STATUS_NUM_CONFLICTED )) && res+=" ${conflicted}~${VCS_STATUS_NUM_CONFLICTED}"
  (( VCS_STATUS_NUM_STAGED     )) && res+=" ${modified}+${VCS_STATUS_NUM_STAGED}"
  (( VCS_STATUS_NUM_UNSTAGED   )) && res+=" ${modified}!${VCS_STATUS_NUM_UNSTAGED}"
  (( VCS_STATUS_NUM_UNTRACKED  )) && res+=" ${untracked}?${VCS_STATUS_NUM_UNTRACKED}"
  typeset -g my_git_format=$res
}
functions -M my_git_formatter 2>/dev/null

unset _t_pick _os_bg _os_fg _dir_bg _dir_fg _dir_short _vcs_bg _vcs_mod_bg _vcs_icon \
      _st_ok_bg _st_ok_fg _st_err_bg _st_err_fg _exec_bg _exec_fg _time_bg _time_fg _char_ok _char_err

(( ! $+functions[p10k] )) || p10k reload
