#!/usr/bin/env bash
#
# install.sh — link this dotfiles repo into $HOME using safe symlinks.
#
# Idempotent: running it twice is a no-op. Nothing is ever deleted: any file
# that would be overwritten is moved to ~/.dotfiles-backup/<timestamp>/ first.
#
# Usage:
#   ./install.sh              link everything, asking before each backup
#   ./install.sh --dry-run    show what would happen, change nothing
#   ./install.sh --yes        link everything, back up without asking
#   ./install.sh --unlink     remove only the symlinks that point into this repo
#
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
HOME_REAL="${HOME:-$(printf '%s\n' ~)}"
BACKUP_ROOT="$HOME_REAL/.dotfiles-backup"
STAMP="$(date +%Y%m%d-%H%M%S)"
BACKUP_DIR="$BACKUP_ROOT/$STAMP"

DRY_RUN=0
ASSUME_YES=0
UNLINK=0

for arg in "$@"; do
  case "$arg" in
    -n|--dry-run) DRY_RUN=1 ;;
    -y|--yes)     ASSUME_YES=1 ;;
    -u|--unlink)  UNLINK=1 ;;
    -h|--help)
      sed -n '2,14p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'
      exit 0
      ;;
    *) echo "install.sh: unknown option '$arg' (try --help)" >&2; exit 2 ;;
  esac
done

# Root-level files and directories mirrored from this repo into $HOME.
TOP_ITEMS=(
  .zshrc .zshenv .bashrc .bash_profile .profile .bash_logout
  .gitconfig .gtkrc-2.0
  .config .fonts .icons .themes
)

linked=0
skipped=0
backed_up=0

log()  { printf '%s\n' "$*"; }
warn() { printf '  ! %s\n' "$*" >&2; }

# Paths inside .config that are managed by the desktop or hold secrets and
# should never be symlinked wholesale; they stay untouched on the host.
is_protected() {
  case "$1" in
    .config/cfg_backups|.config/cfg_backups/*) return 0 ;;
    .config/hyde/themes|.config/hyde/themes/*) return 0 ;;
    .config/gh|.config/gh/*) return 0 ;;
    *) return 1 ;;
  esac
}

confirm() {
  [ "$ASSUME_YES" -eq 1 ] && return 0
  local answer
  read -r -p "      Back up '$1' to $BACKUP_DIR and replace with a symlink? [y/N] " answer
  [[ "$answer" =~ ^[Yy]$ ]]
}

link_one() {
  local rel="$1" src="$REPO/$1" dst="$HOME_REAL/$1"

  is_protected "$rel" && return 0

  if [ -L "$dst" ]; then
    local current
    current="$(readlink -f "$dst" || true)"
    if [ "$current" = "$(readlink -f "$src")" ]; then
      skipped=$((skipped + 1))
      return 0
    fi
  fi

  if [ "$DRY_RUN" -eq 1 ]; then
    if [ -e "$dst" ] && [ ! -L "$dst" ]; then
      log "  would back up and link  $rel"
    else
      log "  would link             $rel"
    fi
    return 0
  fi

  if [ -e "$dst" ] || [ -L "$dst" ]; then
    if ! confirm "$rel"; then
      warn "kept existing $rel (not linked)"
      return 0
    fi
    mkdir -p "$(dirname "$BACKUP_DIR/$rel")"
    mv "$dst" "$BACKUP_DIR/$rel"
    backed_up=$((backed_up + 1))
  fi

  mkdir -p "$(dirname "$dst")"
  ln -sfn "$src" "$dst"
  linked=$((linked + 1))
}

unlink_one() {
  local dst="$HOME_REAL/$1"
  [ -L "$dst" ] || return 0
  case "$(readlink -f "$dst" 2>/dev/null || true)" in
    "$REPO"/*)
      if [ "$DRY_RUN" -eq 1 ]; then
        log "  would unlink  $1"
      else
        rm -f "$dst"
        log "  unlinked      $1"
      fi
      ;;
  esac
}

if [ ! -d "$REPO/.config" ]; then
  echo "install.sh: run this from the dotfiles repo (no .config/ found at $REPO)" >&2
  exit 1
fi

if [ "$UNLINK" -eq 1 ]; then
  log "Removing only symlinks that point into $REPO"
  for item in "${TOP_ITEMS[@]}"; do
    unlink_one "$item"
  done
  for dir in "$REPO"/.config/*/; do
    [ -d "$dir" ] || continue
    unlink_one ".config/$(basename "$dir")"
  done
  log "Done."
  [ "$DRY_RUN" -eq 1 ] && log "(dry run: nothing was changed)"
  exit 0
fi

log "Repo:   $REPO"
log "Target: $HOME_REAL"
[ "$DRY_RUN" -eq 1 ] && log "Mode:   dry run"
log ""

for item in "${TOP_ITEMS[@]}"; do
  [ -e "$REPO/$item" ] || continue
  if [ "$item" = ".config" ]; then
    for dir in "$REPO"/.config/*/; do
      [ -d "$dir" ] || continue
      link_one ".config/$(basename "$dir")"
    done
    continue
  fi
  link_one "$item"
done

log ""
if [ "$DRY_RUN" -eq 1 ]; then
  log "Dry run finished: no changes were made."
else
  log "Linked: $linked   Already correct: $skipped   Files backed up: $backed_up"
  [ "$backed_up" -gt 0 ] && log "Backups: $BACKUP_DIR"
  log "Restart your shell (or log out of the desktop) to apply the changes."
fi
