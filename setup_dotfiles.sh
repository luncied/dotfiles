#!/usr/bin/env bash
set -e

DOTFILES_DIR="$HOME/dotfiles"
REPO_URL="git@github.com:luncied/dotfiles.git"
BACKUP_DIR="$HOME/.dotfiles_backup"
THEME_STATE_FILE="$HOME/.p10k.theme.local"

# ==========================================
# DETECCIÓN DE SISTEMA OPERATIVO Y ENTORNO
# ==========================================
OS_FAMILIA="desconocido"
IS_PROOT="false"
INSTALL_CMD=""
PACKAGES=""
SUDO="sudo"
[ "$(id -u)" -eq 0 ] && SUDO=""

if grep -qi 'proot' /proc/version 2>/dev/null || [[ "$(uname -r 2>/dev/null)" == *PRoot* ]] || [[ -n "${PROOT_TMP_DIR:-}" ]]; then
  IS_PROOT="true"
fi

if [[ -n "${TERMUX_VERSION:-}" ]]; then
  OS_FAMILIA="termux"
  SUDO=""
  INSTALL_CMD="pkg install -y"
  PACKAGES="zsh git eza bat neovim ripgrep fd fzf clang make nodejs unzip wget curl python termux-api proot-distro"
elif [[ "$OSTYPE" == "linux-gnu"* ]]; then
  OS_FAMILIA="linux"
  # shellcheck disable=SC1091
  source /etc/os-release
  if [[ "$ID" == "arch" || "${ID_LIKE:-}" == *"arch"* ]]; then
    INSTALL_CMD="$SUDO pacman -Sy --needed --noconfirm"
    PACKAGES="zsh git eza bat neovim ripgrep fd fzf gcc make npm unzip wget curl python python-pip python-pynvim"
    [[ "$IS_PROOT" == "false" ]] && PACKAGES="$PACKAGES xclip wl-clipboard"
  elif [[ "$ID" == "kali" || "$ID" == "parrot" || "$ID" == "debian" || "${ID_LIKE:-}" == *"debian"* ]]; then
    $SUDO apt-get update || true
    INSTALL_CMD="$SUDO apt-get install -y"
    PACKAGES="zsh git eza neovim ripgrep fd-find build-essential npm unzip wget curl python3 python3-pip python3-pynvim"
    [[ "$IS_PROOT" == "false" ]] && PACKAGES="$PACKAGES xclip wl-clipboard"
  fi
elif [[ "$OSTYPE" == "darwin"* ]]; then
  OS_FAMILIA="macos"
  SUDO=""
  INSTALL_CMD="brew install"
  PACKAGES="zsh git eza bat neovim ripgrep fd gcc make node unzip wget curl python"
fi

# ==========================================
# FUNCIÓN: ENLACE IMPOSITIVO Y BACKUP
# ==========================================
safe_link() {
  local target_path="$1" # ej. /home/usuario/.zshrc
  local repo_name="$2"   # ej. .zshrc
  local repo_file="$DOTFILES_DIR/$repo_name"

  mkdir -p "$BACKUP_DIR"

  local backup_name="${repo_name//\//_}.bak"
  local backup_file="$BACKUP_DIR/$backup_name"

  if [ -e "$target_path" ] && [ ! -L "$target_path" ]; then
    echo "📦 Moviendo configuración del sistema a backup: $backup_name"
    mv "$target_path" "$backup_file"
  elif [ -L "$target_path" ]; then
    rm -f "$target_path"
  fi

  if [ -e "$repo_file" ]; then
    echo "🔗 Enlazando: $target_path -> $repo_name"
    ln -sfn "$repo_file" "$target_path"
  else
    echo "⚠️  Advertencia: $repo_name no existe en tu repositorio aún."
  fi
}

# ==========================================
# GENERADORES DE MÓDULOS EN EL REPOSITORIO
# ==========================================
ensure_p10k_themes_module() {
  local themes_file="$DOTFILES_DIR/.p10k.themes.zsh"
  if [ -f "$themes_file" ] && [ "${1:-}" != "--force" ]; then
    return 0
  fi

  echo "🎨 Generando módulo de 17 paletas P10k en $themes_file..."
  cat <<'P10K_THEMES_EOF' >"$themes_file"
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
P10K_THEMES_EOF
}

ensure_termux_module() {
  local termux_zsh="$DOTFILES_DIR/.zshrc.termux"
  if [ -f "$termux_zsh" ] && [ "${1:-}" != "--force" ]; then
    return 0
  fi

  echo "📱 Generando módulo Termux + proot en $termux_zsh..."
  cat <<'TERMUX_ZSH_EOF' >"$termux_zsh"
# === Configuración exclusiva de Termux ===
export PATH="$HOME/go/bin:$HOME/.local/bin:$PATH"

# Lanzador limpio de Arch Linux en proot-distro (usuario luncie + carpetas compartidas)
arch() {
  local bind_args=(
    --user luncie
    --shared-tmp
    --bind "$HOME/shared:/home/luncie/shared"
  )
  [[ -d "$HOME/storage/downloads" ]] && bind_args+=(--bind "$HOME/storage/downloads:/home/luncie/downloads")

  if [ "$#" -gt 0 ]; then
    proot-distro login archlinux "${bind_args[@]}" -- "$@"
  else
    proot-distro login archlinux "${bind_args[@]}"
  fi
}

# Acceso directo como root a Arch en proot-distro (solo para mantenimiento)
arch-root() {
  if [ "$#" -gt 0 ]; then
    proot-distro login archlinux --shared-tmp -- "$@"
  else
    proot-distro login archlinux --shared-tmp
  fi
}
TERMUX_ZSH_EOF
}

ensure_zshrc_hooks() {
  local zshrc_repo="$DOTFILES_DIR/.zshrc"
  [ ! -f "$zshrc_repo" ] && return 0

  if ! grep -q '.p10k.themes.zsh' "$zshrc_repo"; then
    echo "🧩 Conectando selector de temas y módulo Termux al final de $zshrc_repo..."
    cat <<'HOOK_EOF' >>"$zshrc_repo"

# === Módulos gestionados por setup_dotfiles.sh ===
[[ -f "$HOME/.p10k.themes.zsh" ]] && source "$HOME/.p10k.themes.zsh"
if [[ -n "${TERMUX_VERSION:-}" ]] && [[ -f "$HOME/.zshrc.termux" ]]; then
  source "$HOME/.zshrc.termux"
fi
HOOK_EOF
  fi
}

link_botctl() {
  local botctl_src="$DOTFILES_DIR/botctl"
  [ ! -d "$botctl_src" ] && return 0

  mkdir -p "$HOME/.local/bin" "$HOME/.local/share"
  chmod +x "$botctl_src/bin/botctl"
  safe_link "$HOME/.local/bin/botctl" "botctl/bin/botctl"
  safe_link "$HOME/.local/share/botctl" "botctl"

  if [[ "$OS_FAMILIA" == "termux" ]]; then
    mkdir -p "$HOME/.shortcuts"
    chmod +x "$botctl_src/shortcuts/bots.sh"
    safe_link "$HOME/.shortcuts/bots.sh" "botctl/shortcuts/bots.sh"
  fi
}

restore_botctl() {
  restore_item "$HOME/.local/bin/botctl" "botctl/bin/botctl"
  restore_item "$HOME/.local/share/botctl" "botctl"
  restore_item "$HOME/.shortcuts/bots.sh" "botctl/shortcuts/bots.sh"
}

apply_links() {
  ensure_p10k_themes_module
  ensure_termux_module
  ensure_zshrc_hooks

  safe_link "$HOME/.zshrc" ".zshrc"
  safe_link "$HOME/.p10k.zsh" "p10k-user.zsh"
  safe_link "$HOME/.p10k.themes.zsh" ".p10k.themes.zsh"
  safe_link "$HOME/.eza.plugin.zsh" ".eza.plugin.zsh"
  safe_link "$HOME/.bat.plugin.zsh" ".bat.plugin.zsh"
  safe_link "$HOME/.config/nvim" ".config/nvim"
  link_botctl

  if [[ "$OS_FAMILIA" == "termux" ]]; then
    mkdir -p "$HOME/.termux"
    safe_link "$HOME/.zshrc.termux" ".zshrc.termux"
    rm -f "$HOME/.termux/termux.properties" "$HOME/.config/termux/termux.properties"
    cp "$DOTFILES_DIR/.termux/termux.properties" "$HOME/.termux/termux.properties"
    chmod 600 "$HOME/.termux/termux.properties"
    safe_link "$HOME/.termux/colors.properties" ".termux/colors.properties"
    command -v termux-reload-settings &>/dev/null && termux-reload-settings
  fi
}

# ==========================================
# RUTINAS PRINCIPALES
# ==========================================
do_install() {
  echo "==> 1. Instalando dependencias del sistema ($OS_FAMILIA | proot=$IS_PROOT)..."

  if [[ "$OS_FAMILIA" == "termux" ]]; then
    pkg update -y || true
  elif [[ "$OS_FAMILIA" == "linux" && "$IS_PROOT" == "true" && -f /etc/pacman.conf ]]; then
    echo "🛠️  Detectado Arch en proot: ajustando CheckSpace y DisableSandbox..."
    $SUDO sed -i 's/^CheckSpace/#CheckSpace/' /etc/pacman.conf
    $SUDO sed -i 's/^#DisableSandbox/DisableSandbox/' /etc/pacman.conf
  fi

  FAILED_PACKAGES=()

  if ! $INSTALL_CMD $PACKAGES; then
    echo -e "\n⚠️ Falló la instalación en bloque. Aislando paquetes problemáticos e instalando uno por uno...\n"
    for pkg in $PACKAGES; do
      if ! $INSTALL_CMD "$pkg" >/dev/null 2>&1; then
        FAILED_PACKAGES+=("$pkg")
        echo "❌ Falló: $pkg"
      else
        echo "✅ Instalado: $pkg"
      fi
    done
  fi

  if [[ "$OS_FAMILIA" == "linux" ]] && [[ "${ID:-}" == "kali" || "${ID:-}" == "parrot" || "${ID:-}" == "debian" || "${ID_LIKE:-}" == *"debian"* ]]; then
    if ! $INSTALL_CMD bat >/dev/null 2>&1; then
      FAILED_PACKAGES+=("bat")
    else
      mkdir -p ~/.local/bin
      ln -sf /usr/bin/batcat ~/.local/bin/bat 2>/dev/null || true
      ln -sf /usr/bin/fdfind ~/.local/bin/fd 2>/dev/null || true
    fi
  fi

  if [[ "$OS_FAMILIA" == "macos" ]]; then
    if command -v pip3 &>/dev/null; then
      if ! pip3 install --user --upgrade --break-system-packages pynvim >/dev/null 2>&1; then
        FAILED_PACKAGES+=("pynvim (pip3)")
      fi
    fi
  fi

  if [ ${#FAILED_PACKAGES[@]} -ne 0 ]; then
    echo -e "\n======================================================"
    echo " ⚠️  REPORTE DE PAQUETES NO INSTALADOS"
    echo "======================================================"
    for failed in "${FAILED_PACKAGES[@]}"; do
      echo "   - $failed"
    done
    echo "======================================================"
    echo "El script continuará, pero algunas herramientas podrían no funcionar al 100%."
    read -p "Presiona Enter para continuar de todos modos..."
  else
    echo "✅ Todas las dependencias se instalaron correctamente."
  fi

  echo -e "\n==> 2. Imponiendo configuraciones de Usuario..."
  mkdir -p "$DOTFILES_DIR/.config" "$HOME/.config" "$BACKUP_DIR"

  if [ ! -d "$DOTFILES_DIR/.config/nvim" ]; then
    echo "✨ Descargando LazyVim base en dotfiles..."
    git clone https://github.com/LazyVim/starter "$DOTFILES_DIR/.config/nvim"
    rm -rf "$DOTFILES_DIR/.config/nvim/.git"
  fi

  echo "==> 3. Imponiendo configuraciones (Backup + Symlinks)..."
  apply_links

  echo "==> 4. Entorno P10k..."
  [ ! -d "$HOME/powerlevel10k" ] && git clone --depth=1 https://github.com/romkatv/powerlevel10k.git "$HOME/powerlevel10k"

  if [[ "$OS_FAMILIA" == "linux" ]]; then
    echo "==> 5. Enlazando Root..."
    $SUDO bash -c '[ ! -d "/root/powerlevel10k" ] && git clone --depth=1 https://github.com/romkatv/powerlevel10k.git /root/powerlevel10k'

    if $SUDO test -f /root/.p10k.zsh && ! $SUDO test -L /root/.p10k.zsh; then
      $SUDO cp /root/.p10k.zsh "$DOTFILES_DIR/p10k-root.zsh"
      $SUDO chown "$(id -un):$(id -gn)" "$DOTFILES_DIR/p10k-root.zsh"
    fi

    $SUDO ln -sf "$DOTFILES_DIR/.zshrc" "/root/.zshrc"
    $SUDO ln -sf "$DOTFILES_DIR/p10k-root.zsh" "/root/.p10k.zsh"
    $SUDO ln -sf "$DOTFILES_DIR/.p10k.themes.zsh" "/root/.p10k.themes.zsh"
    $SUDO mkdir -p /root/.config
    $SUDO ln -sfn "$DOTFILES_DIR/.config/nvim" "/root/.config/nvim"
    $SUDO chsh -s "$(command -v zsh)" root || true
  fi

  if [[ "$OS_FAMILIA" == "termux" ]]; then
    chsh -s zsh || true
    do_termux_proot_setup
  elif [[ "$SHELL" != "$(command -v zsh)" ]]; then
    chsh -s "$(command -v zsh)" "$USER" || $SUDO chsh -s "$(command -v zsh)" "$USER" || true
  fi

  echo -e "\n✅ Instalación e imposición completada. Backups en $BACKUP_DIR"
}

do_update() {
  echo "==> Conectando con GitHub para buscar actualizaciones de otros equipos..."
  cd "$DOTFILES_DIR"
  if [ -d ".git" ]; then
    git pull origin main
    echo "✅ Repositorio actualizado. Tus symlinks reflejan los cambios instantáneamente."
  else
    echo "❌ Este directorio no es un repositorio de Git."
  fi
}

do_push() {
  echo "==> Evaluando cambios en tu entorno local..."
  cd "$DOTFILES_DIR"
  if [ ! -d ".git" ]; then
    git init
    git branch -M main
    git remote add origin "$REPO_URL"
  fi
  git status -s

  git add .
  echo "Abriendo Neovim para redactar el commit..."
  git commit || {
    echo "No hay cambios nuevos o el commit fue cancelado."
    return
  }

  git push -u origin main
  echo "✅ Cambios subidos a GitHub."
}

do_repair_links() {
  echo "==> 🔨 Reparando symlinks rotos (Imponiendo repositorio sin instalar paquetes)..."
  mkdir -p "$BACKUP_DIR" "$HOME/.config"
  apply_links
  echo "✅ Symlinks forzados y conectados al repositorio."
}

do_restore() {
  echo "==> ⏪ Modo Restauración (Revirtiendo a la configuración original del sistema)..."
  if [ ! -d "$BACKUP_DIR" ] || [ -z "$(ls -A "$BACKUP_DIR")" ]; then
    echo "❌ No se encontraron archivos de respaldo en $BACKUP_DIR."
    return
  fi

  restore_item() {
    local target_path="$1"
    local repo_name="$2"
    local backup_name="${repo_name//\//_}.bak"
    local backup_file="$BACKUP_DIR/$backup_name"

    if [ -e "$backup_file" ]; then
      if [ -e "$target_path" ] || [ -L "$target_path" ]; then
        rm -f "$target_path"
      fi
      mv "$backup_file" "$target_path"
      echo "✅ Restaurado: $target_path"
    fi
  }

  restore_item "$HOME/.zshrc" ".zshrc"
  restore_item "$HOME/.p10k.zsh" "p10k-user.zsh"
  restore_item "$HOME/.p10k.themes.zsh" ".p10k.themes.zsh"
  restore_item "$HOME/.zshrc.termux" ".zshrc.termux"
  restore_item "$HOME/.termux/termux.properties" ".termux/termux.properties"
  restore_item "$HOME/.termux/colors.properties" ".termux/colors.properties"
  restore_item "$HOME/.eza.plugin.zsh" ".eza.plugin.zsh"
  restore_item "$HOME/.bat.plugin.zsh" ".bat.plugin.zsh"
  restore_item "$HOME/.config/nvim" ".config/nvim"
  restore_botctl

  echo "🎉 Restauración completada. Los enlaces al repositorio han sido eliminados."
}

do_fonts() {
  echo "==> 🔠 Instalando MesloLGS Nerd Font..."
  local base_url="https://github.com/romkatv/powerlevel10k-media/raw/master"

  if [[ "$OS_FAMILIA" == "termux" ]]; then
    mkdir -p "$HOME/.termux"
    curl -fLsS -o "$HOME/.termux/font.ttf" "$base_url/MesloLGS%20NF%20Regular.ttf"
    command -v termux-reload-settings &>/dev/null && termux-reload-settings
    echo "✅ Fuente instalada y aplicada en Termux (~/.termux/font.ttf)."
    return
  fi

  local font_dir="$HOME/.local/share/fonts"
  [[ "$OS_FAMILIA" == "macos" ]] && font_dir="$HOME/Library/Fonts"
  mkdir -p "$font_dir"

  curl -fLsS -o "$font_dir/MesloLGS NF Regular.ttf" "$base_url/MesloLGS%20NF%20Regular.ttf"
  curl -fLsS -o "$font_dir/MesloLGS NF Bold.ttf" "$base_url/MesloLGS%20NF%20Bold.ttf"
  curl -fLsS -o "$font_dir/MesloLGS NF Italic.ttf" "$base_url/MesloLGS%20NF%20Italic.ttf"
  curl -fLsS -o "$font_dir/MesloLGS NF Bold Italic.ttf" "$base_url/MesloLGS%20NF%20Bold%20Italic.ttf"

  if command -v fc-cache &>/dev/null; then fc-cache -f -v &>/dev/null; fi
  echo "✅ Fuentes instaladas en $font_dir. Configura tu terminal para usar 'MesloLGS NF'."
}

do_git_setup() {
  echo "==> 🔑 Configurando Git (Llave SSH y Template)..."

  local template_file="$DOTFILES_DIR/.gitmessage"
  if [ ! -f "$template_file" ]; then
    echo "📝 Creando template de commit personalizado..."
    cat <<'GITMSG_EOF' >"$template_file"
<tipo>(<alcance>): <título descriptivo>

[Cuerpo detallado del commit explicando el por qué de los cambios]

-------------------☾ ꥟--------------------
  Signed by : Edgar Luna
              <luncie.vii@gmail.com>

  Refs :
-------------------𖤓 ༄--------------------
# Tipos comunes: 
# feat     (nueva función)
# fix      (corrección de error)
# chore    (mantenimiento, actualizar dependencias)
# refactor (optimización de código sin cambiar funcionalidad)
# docs     (cambios en README o documentación)
GITMSG_EOF
  fi

  git config --global commit.template "$template_file"
  git config --global user.name "Edgar Luna"
  git config --global user.email "luncie.vii@gmail.com"
  git config --global core.editor "nvim"

  if [ ! -f "$HOME/.ssh/id_ed25519" ]; then
    ssh-keygen -t ed25519 -C "luncie.vii@gmail.com" -f "$HOME/.ssh/id_ed25519" -N ""
    eval "$(ssh-agent -s)" >/dev/null
    ssh-add "$HOME/.ssh/id_ed25519"
    echo "✅ Llave SSH generada exitosamente."
  else
    echo "✅ Ya existe una llave SSH en este sistema."
  fi

  echo "✅ Git configurado globalmente con tu firma y template."
  echo -e "\nCopia el siguiente bloque y pégalo en GitHub (Settings -> SSH Keys):"
  echo -e "\e[36m--------------------------------------------------------\e[0m"
  cat "$HOME/.ssh/id_ed25519.pub"
  echo -e "\e[36m--------------------------------------------------------\e[0m"
}

do_theme_picker() {
  ensure_p10k_themes_module
  [ ! -L "$HOME/.p10k.themes.zsh" ] && safe_link "$HOME/.p10k.themes.zsh" ".p10k.themes.zsh"

  local current="base"
  [ -f "$THEME_STATE_FILE" ] && current="$(cat "$THEME_STATE_FILE")"

  echo "======================================================"
  echo " 🎨 SELECTOR DE TEMA P10K (Local a este equipo)"
  echo "======================================================"
  echo " Tema activo: $current"
  echo ""
  echo " Catppuccin : mocha | macchiato | frappe | latte"
  echo " Clásicos   : tokyonight | moonlit | tomorrownight"
  echo " Turquesa   : grafito | hielo | abisal | coral"
  echo " Otros      : bosque | carmesi | cobre | amatista | monocromo | lima"
  echo " Original   : base (restaura tu p10k-user.zsh sin overrides)"
  echo "======================================================"
  read -rp "Escribe el nombre del tema (o Enter para cancelar): " chosen
  [ -z "$chosen" ] && return 0

  case "$chosen" in
  base | mocha | macchiato | frappe | latte | tokyonight | moonlit | tomorrownight | grafito | hielo | abisal | coral | bosque | carmesi | cobre | amatista | monocromo | lima)
    printf '%s\n' "$chosen" >"$THEME_STATE_FILE"
    echo "✅ Tema guardado en $THEME_STATE_FILE ($chosen)."
    echo "💡 Al salir del gestor corre 'exec zsh' (o usa 'tema <nombre>' en vivo desde Zsh)."
    ;;
  *)
    echo "❌ Nombre inválido: $chosen"
    ;;
  esac
}

do_termux_proot_setup() {
  if [[ "$OS_FAMILIA" == "termux" ]]; then
    echo "==> 📱 Configurando puente Termux ↔ proot-distro..."
    mkdir -p "$HOME/shared" "$HOME/.shortcuts" "$HOME/.termux"
    ensure_termux_module
    safe_link "$HOME/.zshrc.termux" ".zshrc.termux"

    cat <<'WIDGET_ARCH_EOF' >"$HOME/.shortcuts/arch.sh"
#!/data/data/com.termux/files/usr/bin/bash
BIND_ARGS=(--user luncie --shared-tmp --bind "$HOME/shared:/home/luncie/shared")
[ -d "$HOME/storage/downloads" ] && BIND_ARGS+=(--bind "$HOME/storage/downloads:/home/luncie/downloads")
exec proot-distro login archlinux "${BIND_ARGS[@]}"
WIDGET_ARCH_EOF
    chmod +x "$HOME/.shortcuts/arch.sh"

    grep -q '^allow-external-apps' "$HOME/.termux/termux.properties" 2>/dev/null ||
      echo "allow-external-apps = true" >>"$HOME/.termux/termux.properties"
    command -v termux-reload-settings &>/dev/null && termux-reload-settings

    echo "✅ Puente listo:"
    echo "   • Carpeta compartida : ~/shared <-> /home/luncie/shared"
    echo "   • Comandos en Zsh    : arch | arch-root"
    echo "   • Widget creado      : ~/.shortcuts/arch.sh"

  elif [[ "$IS_PROOT" == "true" && -f /etc/pacman.conf ]]; then
    echo "==> 🐧 Afinando Arch Linux dentro de proot-distro..."
    $SUDO sed -i 's/^CheckSpace/#CheckSpace/' /etc/pacman.conf
    $SUDO sed -i 's/^#Color/Color/' /etc/pacman.conf
    $SUDO sed -i 's/^#ParallelDownloads/ParallelDownloads/' /etc/pacman.conf
    $SUDO sed -i 's/^#DisableSandbox/DisableSandbox/' /etc/pacman.conf

    $SUDO ln -sf /usr/share/zoneinfo/America/Mexico_City /etc/localtime
    $SUDO sed -i 's/^#en_US.UTF-8 UTF-8/en_US.UTF-8 UTF-8/' /etc/locale.gen
    $SUDO sed -i 's/^#es_MX.UTF-8 UTF-8/es_MX.UTF-8 UTF-8/' /etc/locale.gen
    $SUDO locale-gen
    echo 'LANG=en_US.UTF-8' | $SUDO tee /etc/locale.conf >/dev/null

    echo "✅ Arch en proot-distro afinado (pacman.conf, CDMX y locales UTF-8)."
  else
    echo "ℹ️  Entorno detectado: $OS_FAMILIA (proot=$IS_PROOT)."
    echo "   Esta rutina solo aplica dentro de Termux o de Arch en proot-distro."
  fi
}

# ==========================================
# MENÚ INTERACTIVO (LOOP)
# ==========================================
while true; do
  clear
  echo "======================================================"
  echo " ⚙️  GESTOR DE DOTFILES DIRECTO ($OS_FAMILIA | proot=$IS_PROOT)"
  echo "======================================================"
  echo " 1) 🚀 Instalar (Respalda sistema y fuerza repo)"
  echo " 2) ⬇️  Descargar de GitHub (Actualizar sistema)"
  echo " 3) ⬆️  Subir a GitHub (Guardar cambios locales)"
  echo " 4) 🔨 Reparar Enlaces (Reconectar symlinks rotos)"
  echo " 5) ⏪ Restaurar Sistema (Deshacer instalación)"
  echo " 6) 🔠 Instalar Nerd Fonts (MesloLGS NF)"
  echo " 7) 🔑 Configurar GitHub (Llave SSH y Firma)"
  echo " 8) 🎨 Cambiar tema P10k (local a este equipo)"
  echo " 9) 📱 Configurar Termux / Afinar proot-distro"
  echo " 0) ❌ Salir"
  echo "======================================================"
  read -rp "Selecciona una opción [0-9]: " OPCION

  case $OPCION in
  1) do_install ;;
  2) do_update ;;
  3) do_push ;;
  4) do_repair_links ;;
  5) do_restore ;;
  6) do_fonts ;;
  7) do_git_setup ;;
  8) do_theme_picker ;;
  9) do_termux_proot_setup ;;
  0)
    echo "Saliendo del gestor..."
    exit 0
    ;;
  *) echo "Opción inválida." ;;
  esac

  echo ""
  read -rp "Presiona Enter para volver al menú..."
done
