#!/usr/bin/env bash
# caution design :: clean uninstall + restore
set -Eeuo pipefail
HOME_DIR="${HOME:-}"
CAUTION_HOME="${CAUTION_HOME:-$HOME_DIR/.config/caution}"
PREFIX="${PREFIX:-}"
DRY=0; FORCE=0; RESTORE=0; KEEP=0
BLOCK_START='# >>> caution >>>'
BLOCK_END='# <<< caution <<<'
FONT_SHA="F2A5EA6CFAB397445FFAB00C0370927B66D61E560A05DB5DB271B42006381C1A"
for a in "$@"; do
  case "$a" in
    --dry-run) DRY=1 ;; --restore) RESTORE=1 ;; --keep-payload) KEEP=1 ;; --force) FORCE=1 ;;
    -h|--help)
      printf '%s\n' 'caution design :: clean uninstall + restore' \
        'usage: bash uninstall.sh [--restore] [--keep-payload] [--dry-run] [--force] [-h]'
      exit 0 ;;
    *) printf 'unknown flag: %s\n' "$a" >&2; exit 2 ;;
  esac
done
case "$PREFIX" in *com.termux*) ;; *) [ "$FORCE" = 1 ] || { printf 'Termux prefix required. use --force.\n' >&2; exit 1; } ;; esac
run() { if [ "$DRY" = 1 ]; then printf '[dry] %s\n' "$*"; else "$@"; fi; }
ok() { printf ' ok  %s\n' "$*"; }

restore_newest() {
  local base="$1" dest
  local f
  dest=""
  for f in "$base".caution.bak.*; do
    [ -f "$f" ] && dest="$f"
  done
  [ -n "$dest" ] || return 0
  run cp -p "$dest" "$base"
  ok "restored $base"
}

if [ "$RESTORE" = 1 ]; then
  restore_newest "$HOME_DIR/.zshrc"
  restore_newest "$HOME_DIR/.termux/termux.properties"
  restore_newest "$HOME_DIR/.termux/font.ttf"
fi

zshrc="$HOME_DIR/.zshrc"
if [ "$DRY" = 0 ] && [ -f "$zshrc" ]; then
  awk -v s="$BLOCK_START" -v e="$BLOCK_END" '
    $0==s { skip=1 } !skip { print } $0==e { skip=0 }
  ' "$zshrc" > "$zshrc.caution.tmp.$$"
  mv "$zshrc.caution.tmp.$$" "$zshrc"
  ok "zshrc clean"
fi

props="$HOME_DIR/.termux/termux.properties"
if [ "$DRY" = 0 ] && [ -f "$props" ]; then
  sed -i '/^# caution input row$/d;/^extra-keys = \[\['"'"'ESC'"'"'/d' "$props" 2>/dev/null || true
  ok "extra keys clean"
fi

if [ -d "$PREFIX/bin" ]; then
  for f in "$CAUTION_HOME/bin/"*; do
    [ -f "$f" ] || continue
    link="$PREFIX/bin/$(basename "$f")"
    if [ -L "$link" ] && [ "$(readlink "$link")" = "$f" ]; then run rm -f "$link"; ok "unlinked $(basename "$link")"; fi
  done
fi

font="$HOME_DIR/.termux/font.ttf"
if [ "$DRY" = 0 ] && [ -f "$font" ]; then
  sum="$(sha256sum "$font" | awk '{print $1}' | tr '[:lower:]' '[:upper:]')"
  if [ "$sum" = "$FONT_SHA" ]; then run rm -f "$font"; ok "bundled font removed"; else ok "custom font left"; fi
fi

if [ "$KEEP" = 0 ] && [ "$DRY" = 0 ] && [ -d "$CAUTION_HOME" ] && [ ! -d "$CAUTION_HOME/.git" ]; then
  case "$CAUTION_HOME" in "$HOME_DIR"|/) ;; *) run rm -rf "$CAUTION_HOME"; ok "payload removed" ;; esac
fi
printf 'caution design uninstalled. backups kept.\n'
