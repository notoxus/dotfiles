#!/usr/bin/env bash

set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PRIMARY_COMPONENTS=(fastfetch ghostty niri noctalia nvim starship tmux zsh)
COMPONENTS=("${PRIMARY_COMPONENTS[@]}" btop onlyoffice yazi)

ACTION="copy"
INSTALL_MODE="copy"
DRY_RUN=false

usage() {
  cat <<EOF
Usage:
  $0 list
  $0 check <component... | all>
  $0 [--link] [--dry-run] <component... | all>

Commands:
  list        List components
  check       Check dependencies; 'all' checks every component

Options:
  --link      Symlink files into HOME
  --dry-run   Show file operations without changing HOME

Examples:
  $0 check zsh tmux ghostty
  $0 all
  $0 niri noctalia
  $0 --link all
EOF
}


contains() {
  local wanted="$1" item
  shift
  for item in "$@"; do
    [[ "$item" == "$wanted" ]] && return 0
  done
  return 1
}

is_seed_once() {
  local list="$DOTFILES_DIR/$1/.seed-once"
  [[ -f "$list" ]] && grep -qxF -- "$2" "$list"
}

component_exists() {
  contains "$1" "${COMPONENTS[@]}"
}


list_components() {
  printf 'Components:\n'
  printf '  %s\n' "${COMPONENTS[@]}"
  printf "\nSpecific only:\n  btop\n  onlyoffice\n  yazi\n"
}


expand_selection() {
  local name candidate

  SELECTED_COMPONENTS=()

  for name in "$@"; do
    if [[ "$name" == "all" ]]; then
      for candidate in "${PRIMARY_COMPONENTS[@]}"; do
        contains "$candidate" "${SELECTED_COMPONENTS[@]}" || SELECTED_COMPONENTS+=("$candidate")
      done
    elif component_exists "$name"; then
      contains "$name" "${SELECTED_COMPONENTS[@]}" || SELECTED_COMPONENTS+=("$name")
    else
      echo "Unknown component: $name" >&2
      echo "Run '$0 list' to see available components." >&2
      exit 1
    fi
  done
}


probe_available() {
  local probes="$1" probe
  local IFS='|'

  for probe in $probes; do
    if [[ "$probe" == file:* ]]; then
      [[ -r "${probe#file:}" ]] && return 0
    elif command -v "$probe" >/dev/null 2>&1; then
      return 0
    fi
  done
  return 1
}


check_dependency() {
  local component="$1" level="$2" probes="$3" label="$4"

  if probe_available "$probes"; then
    printf '  [ok]               %-10s %s\n' "$component" "$label"
  else
    printf '  [missing:%-8s] %-10s %s\n' "$level" "$component" "$label"
    if [[ "$level" == "required" ]]; then
      ((REQUIRED_MISSING += 1))
    else
      ((OPTIONAL_MISSING += 1))
    fi
  fi
}


verify_manually() {
  printf '  [verify:%-9s] %-10s %s\n' "$2" "$1" "$3"
}


check_component() {
  case "$1" in
    btop)
      check_dependency btop required btop btop
      ;;
    fastfetch)
      check_dependency fastfetch required fastfetch Fastfetch
      verify_manually fastfetch optional 'Nerd Font for interface glyphs'
      ;;
    ghostty)
      check_dependency ghostty required ghostty Ghostty
      verify_manually ghostty optional 'JetBrainsMono Nerd Font (or change font-family)'
      ;;
    niri)
      check_dependency niri required niri Niri
      check_dependency niri required noctalia 'Noctalia v5 CLI'
      check_dependency niri optional luciole 'File manager (Mod+E)'
      check_dependency niri optional wl-mirror 'Duplicate display mode (Mod+P)'
      check_dependency niri optional jq 'Display mode script'
      ;;
    noctalia)
      check_dependency noctalia required noctalia 'Noctalia v5 CLI'
      ;;
    nvim)
      check_dependency nvim required nvim Neovim
      check_dependency nvim required git 'Git plugin bootstrap'
      check_dependency nvim optional fzf 'fzf-lua search'
      check_dependency nvim optional rg 'ripgrep live grep'
      check_dependency nvim optional 'cc|gcc|clang' 'C compiler for Treesitter parsers'
      verify_manually nvim optional 'Nerd Font for interface glyphs'
      ;;
    onlyoffice)
      check_dependency onlyoffice required onlyoffice-desktopeditors 'ONLYOFFICE Desktop Editors'
      ;;
    starship)
      check_dependency starship required starship Starship
      ;;
    tmux)
      check_dependency tmux required tmux tmux
      check_dependency tmux optional sensors "lm-sensors (the command is 'sensors')"
      check_dependency tmux optional git 'Git for TPM'
      check_dependency tmux optional "file:$HOME/.config/tmux/plugins/tpm/tpm" 'TPM (then Prefix + I)'
      ;;
    yazi)
      check_dependency yazi required yazi Yazi
      verify_manually yazi optional 'Nerd Font for file icons'
      ;;
    zsh)
      check_dependency zsh required zsh Zsh
      check_dependency zsh optional fzf 'fzf integration'
      check_dependency zsh optional zoxide 'zoxide integration'
      check_dependency zsh optional starship 'Starship prompt'
      check_dependency zsh optional \
        "file:/usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh|file:/usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh|file:$HOME/.nix-profile/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh|file:$HOME/.nix-profile/share/zsh-autosuggestions/zsh-autosuggestions.zsh|file:/run/current-system/sw/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh|file:/run/current-system/sw/share/zsh-autosuggestions/zsh-autosuggestions.zsh" \
        'Zsh autosuggestions'
      check_dependency zsh optional \
        "file:/usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh|file:/usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh|file:$HOME/.nix-profile/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh|file:/run/current-system/sw/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh" \
        'Zsh syntax highlighting'
      check_dependency zsh optional eza 'eza tree alias'
      check_dependency zsh optional lazygit 'Lazygit Git interface'
      check_dependency zsh optional bat 'bat syntax highlighting'
      check_dependency zsh optional delta 'Delta Git pager'
      check_dependency zsh optional dust 'dust disk usage'
      check_dependency zsh optional docker 'Docker BentoPDF alias'
      check_dependency zsh optional git Git
      ;;
  esac
}


check_dependencies() {
  local component
  REQUIRED_MISSING=0
  OPTIONAL_MISSING=0

  echo "Dependency check (report only; nothing will be installed):"
  for component in "${SELECTED_COMPONENTS[@]}"; do
    check_component "$component"
  done

  echo
  printf 'Missing: %d required, %d optional detectable dependencies.\n' \
    "$REQUIRED_MISSING" "$OPTIONAL_MISSING"
  printf 'Guides: %s/docs/requirements.md\n' "$DOTFILES_DIR"
  [[ "$REQUIRED_MISSING" -eq 0 ]]
}


backup_path() {
  local dest="$1" backup base suffix

  if [[ -z "${BACKUP_DIR:-}" ]]; then
    base="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"
    BACKUP_DIR="$base"
    suffix=1
    while [[ -e "$BACKUP_DIR" ]]; do
      BACKUP_DIR="$base.$suffix"
      ((suffix += 1))
    done
  fi
  backup="$BACKUP_DIR/${dest#"$HOME"/}"

  if [[ "$DRY_RUN" == true ]]; then
    printf '  [backup]  %s -> %s\n' "$dest" "$backup"
    return
  fi

  mkdir -p "$(dirname "$backup")"
  mv -- "$dest" "$backup"
  printf '  [backup]  %s -> %s\n' "$dest" "$backup"
}


deploy_file() {
  local src="$1" dest="$2"

  if [[ "$INSTALL_MODE" == "copy" && -f "$dest" && ! -L "$dest" ]] && cmp -s -- "$src" "$dest"; then
    printf '  [ok]      %s\n' "$dest"
    return
  fi
  if [[ "$INSTALL_MODE" == "link" && -L "$dest" && "$(readlink "$dest")" == "$src" ]]; then
    printf '  [ok]      %s\n' "$dest"
    return
  fi
  if [[ -e "$dest" || -L "$dest" ]]; then
    backup_path "$dest"
  fi

  if [[ "$DRY_RUN" == true ]]; then
    printf '  [%-7s] %s -> %s\n' "$INSTALL_MODE" "$src" "$dest"
    return
  fi

  mkdir -p "$(dirname "$dest")"
  if [[ "$INSTALL_MODE" == "copy" ]]; then
    cp -a -- "$src" "$dest"
  else
    ln -s -- "$src" "$dest"
  fi
  printf '  [%-7s] %s -> %s\n' "$INSTALL_MODE" "$src" "$dest"
}


install_component() {
  local name="$1" component_dir="$DOTFILES_DIR/$1" file rel

  printf 'Installing %s (%s):\n' "$name" "$INSTALL_MODE"
  while IFS= read -r -d '' file; do
    rel="${file#"$component_dir"/}"
    if is_seed_once "$name" "$rel"; then
      if [[ -e "$HOME/$rel" ]]; then
        printf '  [keep]    %s\n' "$HOME/$rel"
        continue
      fi
      ( INSTALL_MODE=copy; deploy_file "$file" "$HOME/$rel" )
      continue
    fi
    deploy_file "$file" "$HOME/$rel"
  done < <(find "$component_dir" -type f ! -name .seed-once -print0 | sort -z)
}


[[ $# -gt 0 ]] || {
  usage
  exit 1
}

case "$1" in
  list)
    list_components
    exit 0
    ;;
  check)
    ACTION="check"
    shift
    ;;
  --help|-h)
    usage
    exit 0
    ;;
esac

declare -a REQUESTED=()
while [[ $# -gt 0 ]]; do
  case "$1" in
    --link) INSTALL_MODE="link" ;;
    --dry-run) DRY_RUN=true ;;
    --help|-h)
      usage
      exit 0
      ;;
    --*)
      echo "Unknown option: $1" >&2
      exit 1
      ;;
    *) REQUESTED+=("$1") ;;
  esac
  shift
done

if [[ ${#REQUESTED[@]} -eq 0 ]]; then
  echo "No component selected." >&2
  usage >&2
  exit 1
fi

if [[ "$ACTION" == "check" && ( "$INSTALL_MODE" != "copy" || "$DRY_RUN" == true ) ]]; then
  echo "--link and --dry-run cannot be used with check." >&2
  exit 1
fi

declare -a SELECTED_COMPONENTS=()
expand_selection "${REQUESTED[@]}"

if [[ "$ACTION" == "check" ]]; then
  check_dependencies
else
  for name in "${SELECTED_COMPONENTS[@]}"; do
    install_component "$name"
  done
fi
