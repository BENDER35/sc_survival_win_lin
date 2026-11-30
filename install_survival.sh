#!/usr/bin/env bash
# install_survival.sh — Instalador interactivo de juegos de supervivencia recomendados para Linux.
#
# Fuentes permitidas (100% legales): repositorios de la distribución, Flathub y
# tiendas oficiales (Steam / Epic). No instala nada sin confirmación explícita.
#
# Uso rápido:
#   ./install_survival.sh --list --lang es
#   ./install_survival.sh --dry-run --all --lang en
#   ./install_survival.sh --install cs2,tf2,xonotic
#
set -euo pipefail

SCRIPT_VERSION="1.0.0"
SCRIPT_NAME="$(basename "$0")"
LOG_FILE="${TMPDIR:-/tmp}/survival_installer_linux.log"

LANG_CODE="es"
DRY_RUN=0
ASSUME_YES=0
ACTION=""
INSTALL_IDS=""

# ---------------------------------------------------------------------------
# Mensajes (español / inglés / asturiano-bable)
# ---------------------------------------------------------------------------
declare -A T_ES=(
  [title]="Instalador de juegos de supervivencia recomendados para Linux v${SCRIPT_VERSION}"
  [legal]="Solo fuentes legales: repositorios de tu distro, Flathub y tiendas oficiales. Sin cracks ni claves."
  [usage]="Uso:
  $SCRIPT_NAME --list [--lang es|en|ast]
  $SCRIPT_NAME --check
  $SCRIPT_NAME --install ID[,ID...] [--dry-run] [--yes]
  $SCRIPT_NAME --all [--dry-run] [--yes]
  $SCRIPT_NAME --help"
  [list]="Catálogo de juegos disponibles:"
  [hdr_id]="ID"
  [hdr_name]="NOMBRE"
  [hdr_kind]="TIPO"
  [hdr_note]="NOTA"
  [kind_steam]="Steam"
  [kind_pkg]="Paquete/Flatpak"
  [kind_link]="Tienda (paso manual)"
  [detected]="Entorno detectado:"
  [pm]="Gestor de paquetes"
  [sudo]="sudo disponible"
  [steam]="Steam disponible"
  [flatpak]="Flatpak disponible"
  [dry]="MODO SIMULACIÓN (--dry-run): no se harán cambios."
  [plan]="Plan de instalación:"
  [confirm]="¿Continuar? [s/N] "
  [cancel]="Operación cancelada. No se ha instalado nada."
  [install_pkg]="Instalar paquete '%s' con %s"
  [install_flatpak]="Instalar Flatpak '%s'"
  [install_steam]="Abrir Steam e instalar la aplicación %s (%s)"
  [open_link]="Abrir enlace oficial: %s"
  [steam_missing]="Steam no está instalado. Instálalo desde https://store.steampowered.com/about/ y vuelve a ejecutar el script para: %s"
  [pkg_missing]="No hay paquete conocido para '%s' en este gestor. Consulta el sitio oficial: %s"
  [check_title]="Comprobación del entorno"
  [done]="Proceso terminado. Registro: %s"
  [unknown]="ID desconocido: %s (usa --list para ver los IDs válidos)"
  [no_action]="No has indicado ninguna acción. Usa --help."
  [root_warn]="Estás ejecutando como root; no se usará sudo."
  [no_sudo]="No se encontró sudo. Si no eres root, la instalación puede fallar."
  [error]="Error: %s"
  [yes_flag]="Confirmación automática activada (--yes)."
  [lang_flag]="Idioma: %s"
  [bye]="¡A jugar!"
  [warning]="AVISO"
  [ok]="OK"
)

declare -A T_EN=(
  [title]="Recommended survival installer for Linux v${SCRIPT_VERSION}"
  [legal]="Legal sources only: distro repositories, Flathub and official stores. No cracks or keys."
  [usage]="Usage:
  $SCRIPT_NAME --list [--lang es|en|ast]
  $SCRIPT_NAME --check
  $SCRIPT_NAME --install ID[,ID...] [--dry-run] [--yes]
  $SCRIPT_NAME --all [--dry-run] [--yes]
  $SCRIPT_NAME --help"
  [list]="Available game catalog:"
  [hdr_id]="ID"
  [hdr_name]="NAME"
  [hdr_kind]="TYPE"
  [hdr_note]="NOTE"
  [kind_steam]="Steam"
  [kind_pkg]="Package/Flatpak"
  [kind_link]="Store (manual step)"
  [detected]="Detected environment:"
  [pm]="Package manager"
  [sudo]="sudo available"
  [steam]="Steam available"
  [flatpak]="Flatpak available"
  [dry]="DRY RUN (--dry-run): no changes will be made."
  [plan]="Installation plan:"
  [confirm]="Continue? [y/N] "
  [cancel]="Cancelled. Nothing was installed."
  [install_pkg]="Install package '%s' with %s"
  [install_flatpak]="Install Flatpak '%s'"
  [install_steam]="Open Steam and install app %s (%s)"
  [open_link]="Open official link: %s"
  [steam_missing]="Steam is not installed. Get it at https://store.steampowered.com/about/ and re-run the script for: %s"
  [pkg_missing]="No known package for '%s' with this package manager. Visit: %s"
  [check_title]="Environment check"
  [done]="Finished. Log file: %s"
  [unknown]="Unknown ID: %s (use --list to see valid IDs)"
  [no_action]="No action requested. Use --help."
  [root_warn]="Running as root; sudo will not be used."
  [no_sudo]="sudo not found. If you are not root, installation may fail."
  [error]="Error: %s"
  [yes_flag]="Automatic confirmation enabled (--yes)."
  [lang_flag]="Language: %s"
  [bye]="Have fun!"
  [warning]="WARNING"
  [ok]="OK"
)

declare -A T_AST=(
  [title]="Instalador de xuegos de supervivencia recomendados pa Linux v${SCRIPT_VERSION}"
  [legal]="Namás fontes llexítimes: repositorios de la distro, Flathub y tiendes oficiales. Nun s'usen cracks nin claves."
  [usage]="Usu:
  $SCRIPT_NAME --list [--lang es|en|ast]
  $SCRIPT_NAME --check
  $SCRIPT_NAME --install ID[,ID...] [--dry-run] [--yes]
  $SCRIPT_NAME --all [--dry-run] [--yes]
  $SCRIPT_NAME --help"
  [list]="Catálogu de xuegos disponibles:"
  [hdr_id]="ID"
  [hdr_name]="NOME"
  [hdr_kind]="TIPU"
  [hdr_note]="NOTA"
  [kind_steam]="Steam (gratis)"
  [kind_pkg]="Paquete/Flatpak"
  [kind_link]="Tienda (pasu manual)"
  [detected]="Entornu detectáu:"
  [pm]="Xestor de paquetes"
  [sudo]="sudo disponible"
  [steam]="Steam disponible"
  [flatpak]="Flatpak disponible"
  [dry]="MODO SIMULACIÓN (--dry-run): nun se van facer cambeos."
  [plan]="Plan d'instalación:"
  [confirm]="¿Siguir? [s/N] "
  [cancel]="Operación cancelada. Nun s'instaló nada."
  [install_pkg]="Instalar el paquete '%s' con %s"
  [install_flatpak]="Instalar el Flatpak '%s'"
  [install_steam]="Abrir Steam ya instalar l'aplicación %s (%s)"
  [open_link]="Abrir enllaz oficial: %s"
  [steam_missing]="Steam nun tá instaláu. Instálalu dende https://store.steampowered.com/about/ y vuelve a executar el script pa: %s"
  [pkg_missing]="Nun hai paquete conocíu pa '%s' nesti xestor. Mira la web oficial: %s"
  [check_title]="Comprobación del entornu"
  [done]="Procesu termináu. Rexistru: %s"
  [unknown]="ID desconocíu: %s (usa --list pa ver los IDs válidos)"
  [no_action]="Nun indicasti nenguna aición. Usa --help."
  [root_warn]="Tás executando como root; nun s'usará sudo."
  [no_sudo]="Nun s'atopó sudo. Si nun yes root, la instalación pue fallar."
  [error]="Error: %s"
  [yes_flag]="Confirmación automática activada (--yes)."
  [lang_flag]="Idioma: %s"
  [bye]="¡A xugar!"
  [warning]="AVISU"
  [ok]="OK"
)

t() {
  local dict_name
  case "$LANG_CODE" in
    es) dict_name=T_ES ;;
    en) dict_name=T_EN ;;
    ast) dict_name=T_AST ;;
    *) dict_name=T_ES ;;
  esac
  local -n dict="$dict_name"
  printf '%s' "${dict[$1]:-$1}"
}

say() { printf '%s\n' "$1"; }
log() { printf '[%s] %s\n' "$(date '+%Y-%m-%d %H:%M:%S')" "$1" >> "$LOG_FILE"; }
log_say() { say "$1"; log "$1"; }

# id|nombre|tipo|steam_app|apt|dnf|pacman|zypper|flatpak|url|nota
CATALOG=(
  "rust|Rust|steam|252490|-|-|-|-|-|https://store.steampowered.com/app/252490/|Supervivencia multijugador"
  "valheim|Valheim|steam|892970|-|-|-|-|-|https://store.steampowered.com/app/892970/|Supervivencia y construcción"
  "cataclysmdda|Cataclysm-DDA|pkg|-|cataclysm-dda|cataclysm-dda|cataclysm-dda|-|-|https://cataclysmdda.org/|Supervivencia postapocalíptica, libre"
)

PM="unknown"
FLATPAK_OK=0
STEAM_OK=0
SUDO_OK=0
APT_UPDATED=0
WARNINGS=0

detect_environment() {
  if [[ $EUID -eq 0 ]]; then
    SUDO_OK=1
    say "$(t root_warn)"
  elif command -v sudo >/dev/null 2>&1; then
    SUDO_OK=1
  else
    say "$(t no_sudo)"
  fi

  if command -v apt-get >/dev/null 2>&1; then PM="apt"
  elif command -v dnf >/dev/null 2>&1; then PM="dnf"
  elif command -v pacman >/dev/null 2>&1; then PM="pacman"
  elif command -v zypper >/dev/null 2>&1; then PM="zypper"
  fi

  command -v flatpak >/dev/null 2>&1 && FLATPAK_OK=1 || FLATPAK_OK=0
  command -v steam >/dev/null 2>&1 && STEAM_OK=1 || STEAM_OK=0
  if (( ! STEAM_OK )) && command -v flatpak >/dev/null 2>&1; then
    flatpak list --app 2>/dev/null | grep -qi 'steam' && STEAM_OK=1 || true
  fi
}

show_environment() {
  say "$(t check_title)"
  say "----------------------------------------"
  say "$(t pm): $PM"
  say "$(t sudo): $([[ $SUDO_OK -eq 1 ]] && echo yes || echo no)"
  say "$(t flatpak): $([[ $FLATPAK_OK -eq 1 ]] && echo yes || echo no)"
  say "$(t steam): $([[ $STEAM_OK -eq 1 ]] && echo yes || echo no)"
  say "log: $LOG_FILE"
  say "----------------------------------------"
}

show_catalog() {
  printf '%-14s %-22s %-22s %s\n' "$(t hdr_id)" "$(t hdr_name)" "$(t hdr_kind)" "$(t hdr_note)"
  printf '%-14s %-22s %-22s %s\n' '--------------' '----------------------' '----------------------' '--------------------'
  local row id name kind steam_app pkg_apt pkg_dnf pkg_pacman pkg_zypper flatpak url note kind_label
  for row in "${CATALOG[@]}"; do
    IFS='|' read -r id name kind steam_app pkg_apt pkg_dnf pkg_pacman pkg_zypper flatpak url note <<< "$row"
    case "$kind" in
      steam) kind_label="$(t kind_steam)" ;;
      pkg) kind_label="$(t kind_pkg)" ;;
      *) kind_label="$(t kind_link)" ;;
    esac
    printf '%-14s %-22s %-22s %s\n' "$id" "$name" "$kind_label" "$note"
  done
}

valid_id() {
  local wanted="$1" row id
  for row in "${CATALOG[@]}"; do
    id="${row%%|*}"
    [[ "$id" == "$wanted" ]] && return 0
  done
  return 1
}

warn() {
  say "$(t warning): $1"
  log "WARNING: $1"
  WARNINGS=$((WARNINGS + 1))
}

run_privileged() {
  local -a cmd=("$@")
  if [[ $DRY_RUN -eq 1 ]]; then
    printf '  $ %s\n' "${cmd[*]}"
    return 0
  fi
  if [[ $EUID -eq 0 ]]; then
    "${cmd[@]}"
  else
    sudo "${cmd[@]}"
  fi
}

install_one() {
  local wanted="$1" row id name kind steam_app pkg_apt pkg_dnf pkg_pacman pkg_zypper flatpak url note
  local pkg="" label=""
  for row in "${CATALOG[@]}"; do
    IFS='|' read -r id name kind steam_app pkg_apt pkg_dnf pkg_pacman pkg_zypper flatpak url note <<< "$row"
    [[ "$id" == "$wanted" ]] || continue

    case "$kind" in
      steam)
        label=$(printf "$(t install_steam)" "$steam_app" "$name")
        say "  - $label"
        if [[ $DRY_RUN -eq 1 ]]; then
          printf '  $ steam "steam://install/%s"\n' "$steam_app"
        elif [[ $STEAM_OK -eq 1 ]]; then
          steam "steam://install/$steam_app" || warn "Steam no pudo iniciar la instalación de $name"
        else
          warn "$(printf "$(t steam_missing)" "$name")"
        fi
        ;;
      pkg)
        case "$PM" in
          apt) pkg="$pkg_apt" ;;
          dnf) pkg="$pkg_dnf" ;;
          pacman) pkg="$pkg_pacman" ;;
          zypper) pkg="$pkg_zypper" ;;
        esac
        if [[ -n "$pkg" && "$pkg" != "-" ]]; then
          label=$(printf "$(t install_pkg)" "$pkg" "$PM")
          say "  - $label"
          if [[ "$PM" == "apt" && $APT_UPDATED -eq 0 && $DRY_RUN -eq 0 ]]; then
            run_privileged apt-get update
            APT_UPDATED=1
          fi
          case "$PM" in
            apt) run_privileged apt-get install -y "$pkg" ;;
            dnf) run_privileged dnf install -y "$pkg" ;;
            pacman) run_privileged pacman -S --noconfirm --needed "$pkg" ;;
            zypper) run_privileged zypper --non-interactive install "$pkg" ;;
          esac
        elif [[ -n "$flatpak" && "$flatpak" != "-" && $FLATPAK_OK -eq 1 ]]; then
          label=$(printf "$(t install_flatpak)" "$flatpak")
          say "  - $label"
          if [[ $DRY_RUN -eq 0 ]]; then
            flatpak install -y flathub "$flatpak" || warn "Flatpak falló para $name"
          fi
        else
          warn "$(printf "$(t pkg_missing)" "$name" "$url")"
        fi
        ;;
      link)
        if [[ -n "$flatpak" && "$flatpak" != "-" && $FLATPAK_OK -eq 1 ]]; then
          label=$(printf "$(t install_flatpak)" "$flatpak")
          say "  - $label (Heroic / Epic)"
          if [[ $DRY_RUN -eq 0 ]]; then
            flatpak install -y flathub "$flatpak" || warn "Flatpak falló para $name"
          fi
        fi
        say "  - $(printf "$(t open_link)" "$url")"
        if [[ $DRY_RUN -eq 0 ]] && command -v xdg-open >/dev/null 2>&1; then
          xdg-open "$url" >/dev/null 2>&1 || true
        fi
        ;;
    esac
    log "processed: $id ($kind)"
    return 0
  done
  return 1
}

usage() {
  say "$(t title)"
  say "$(t legal)"
  say ""
  say "$(t usage)"
}

main() {
  while [[ $# -gt 0 ]]; do
    case "$1" in
      --list|-l) ACTION="list"; shift ;;
      --check|-c) ACTION="check"; shift ;;
      --install|-i) ACTION="install"; INSTALL_IDS="${2:-}"; shift 2 ;;
      --all|-a) ACTION="all"; shift ;;
      --dry-run|-n) DRY_RUN=1; shift ;;
      --yes|-y) ASSUME_YES=1; shift ;;
      --lang) LANG_CODE="${2:-es}"; shift 2 ;;
      --help|-h) usage; exit 0 ;;
      --version|-V) say "$SCRIPT_VERSION"; exit 0 ;;
      *) say "$(printf "$(t error)" "$(printf "$(t unknown)" "$1")")"; usage; exit 2 ;;
    esac
  done

  case "$LANG_CODE" in es|en|ast) ;; *) LANG_CODE="es" ;; esac
  : > "$LOG_FILE" || true
  detect_environment

  say "=== $(t title) ==="
  say "$(t legal)"
  say "$(printf "$(t lang_flag)" "$LANG_CODE")"

  case "$ACTION" in
    list)
      say ""
      say "$(t list)"
      show_catalog
      exit 0
      ;;
    check)
      say ""
      show_environment
      exit 0
      ;;
    install|all)
      ;;
    *)
      say ""
      say "$(t no_action)"
      usage
      exit 2
      ;;
  esac

  local -a targets=()
  if [[ "$ACTION" == "all" ]]; then
    for row in "${CATALOG[@]}"; do targets+=("${row%%|*}"); done
  else
    local old_ifs="$IFS"
    IFS=',' read -r -a targets <<< "$INSTALL_IDS"
    IFS="$old_ifs"
    (( ${#targets[@]} > 0 )) || { say "$(t no_action)"; exit 2; }
  fi

  for id in "${targets[@]}"; do
    valid_id "$id" || { say "$(printf "$(t unknown)" "$id")"; exit 2; }
  done

  if [[ $DRY_RUN -eq 1 ]]; then say ""; say "$(t dry)"; fi
  if [[ $ASSUME_YES -eq 1 ]]; then say "$(t yes_flag)"; fi
  say ""
  say "$(t plan)"
  say "----------------------------------------"
  for id in "${targets[@]}"; do say "  * $id"; done
  say "----------------------------------------"
  show_environment

  if [[ $DRY_RUN -eq 0 && $ASSUME_YES -eq 0 ]]; then
    read -r -p "$(t confirm)" answer || answer=""
    case "$answer" in
      s|S|si|SI|Si|y|Y|yes|YES|Yes) ;;
      *) say "$(t cancel)"; exit 0 ;;
    esac
  fi

  for id in "${targets[@]}"; do install_one "$id"; done

  say ""
  say "$(printf "$(t done)" "$LOG_FILE")"
  if (( WARNINGS > 0 )); then say "$(t warning): $WARNINGS"; fi
  say "$(t bye)"
  log "finished with $WARNINGS warning(s)"
}

main "$@"
