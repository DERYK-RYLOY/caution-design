#!/usr/bin/env bash
# caution design :: Termux installer
set -Eeuo pipefail
DEFAULT_URL="https://github.com/DERYK-RYLOY/caution-design/archive/refs/heads/main.tar.gz"
self="${BASH_SOURCE[0]:-}"
SRC=""
if [ -n "$self" ] && [ -f "$self" ]; then
  SRC="$(cd "$(dirname "$self")" && pwd)"
fi
if [ -z "$SRC" ] || [ ! -f "$SRC/config/themes.conf" ]; then
  url="${CAUTION_URL:-$DEFAULT_URL}"
  tmp="$(mktemp -d "${TMPDIR:-/tmp}/caution-fetch.XXXXXX")"
  trap 'rm -rf "$tmp"' EXIT
  case "$url" in
    *.tar.gz|*.tgz)
      curl -fsSL "$url" | tar -xz -C "$tmp" || { printf 'download failed: %s\n' "$url" >&2; exit 1; } ;;
    *)
      git clone --depth 1 "$url" "$tmp/src" >/dev/null 2>&1 || { printf 'download failed: %s\n' "$url" >&2; exit 1; } ;;
  esac
  found="$(find "$tmp" -maxdepth 3 -name install.sh -print -quit 2>/dev/null || true)"
  [ -n "$found" ] || { printf 'install.sh not found in download\n' >&2; exit 1; }
  rc=0
  bash "$found" "$@" || rc=$?
  rm -rf "$tmp"
  trap - EXIT
  exit "$rc"
fi
HOME_DIR="${HOME:-}"
CAUTION_HOME="${CAUTION_HOME:-$HOME_DIR/.config/caution}"
PREFIX="${PREFIX:-}"
DRY=0; FORCE=0; OPT_FONT=1; OPT_PLUGINS=1; OPT_UPDATE=1
FONT="JetBrainsMonoNerdFontMono-Regular.ttf"
FONT_SHA="F2A5EA6CFAB397445FFAB00C0370927B66D61E560A05DB5DB271B42006381C1A"
KEYS="extra-keys = [['ESC','/','-','HOME','UP','END','PGUP'],['TAB','CTRL','ALT','LEFT','DOWN','RIGHT','PGDN']]"
BLOCK_START='# >>> caution >>>'
BLOCK_END='# <<< caution <<<'

for a in "$@"; do
  case "$a" in
    --dry-run) DRY=1 ;; --force) FORCE=1 ;; --skip-update) OPT_UPDATE=0 ;;
    --no-font) OPT_FONT=0 ;; --no-plugins) OPT_PLUGINS=0 ;;
    -h|--help)
      printf '%s\n' 'caution design :: Termux installer' \
        'usage: bash install.sh [--skip-update] [--no-font] [--no-plugins] [--dry-run] [--force] [-h]'
      exit 0 ;;
    *) printf 'unknown flag: %s\n' "$a" >&2; exit 2 ;;
  esac
done

run() { if [ "$DRY" = 1 ]; then printf '[dry] %s\n' "$*"; else "$@"; fi; }
ok() { printf ' ok  %s\n' "$*"; }
warn() { printf ' !!  %s\n' "$*"; }
backup() {
  local f="$1" dest
  [ -f "$f" ] || return 0
  dest="$f.caution.bak.$(date +%Y%m%d-%H%M%S)"
  [ -e "$dest" ] && dest="$dest.$$"
  if [ "$DRY" = 0 ]; then cp -p "$f" "$dest"; fi
  printf '     backup %s -> %s\n' "$f" "$dest"
}

case "$PREFIX" in *com.termux*) ;; *)
  if [ "$FORCE" = 0 ]; then printf 'Termux prefix required (got %s). use --force.\n' "${PREFIX:-unset}" >&2; exit 1; fi
  warn "forced outside Termux"
esac

if [ "$DRY" = 0 ]; then
  for c in pkg git curl; do
    command -v "$c" >/dev/null 2>&1 || { printf 'missing command: %s\n' "$c" >&2; exit 1; }
  done
fi

if [ "$OPT_UPDATE" = 1 ]; then run pkg update -y >/dev/null 2>&1 || true; fi
if [ "$DRY" = 0 ]; then
  pkg install -y starship zsh fzf git curl zoxide termux-api >/dev/null || warn "package install had errors"
  for c in starship zsh fzf; do
    command -v "$c" >/dev/null 2>&1 || { printf 'missing command after install: %s\n' "$c" >&2; exit 1; }
  done
fi
ok "packages ready"

if [ "$OPT_FONT" = 1 ]; then
  dest="$HOME_DIR/.termux/font.ttf"
  if [ -s "$dest" ] && [ "$DRY" = 0 ]; then
    sum="$(sha256sum "$dest" | awk '{print $1}' | tr '[:lower:]' '[:upper:]')"
    if [ "$sum" = "$FONT_SHA" ]; then ok "font already staged"; else
      backup "$dest"; run mkdir -p "$HOME_DIR/.termux"; run cp "$SRC/fonts/$FONT" "$dest"
      termux-reload-settings >/dev/null 2>&1 || true; ok "font installed"
    fi
  else
    run mkdir -p "$HOME_DIR/.termux"
    run cp "$SRC/fonts/$FONT" "$dest"
    ok "font staged"
  fi
fi

run mkdir -p "$CAUTION_HOME"
for d in config bin tools; do
  [ -d "$SRC/$d" ] || continue
  run cp -R "$SRC/$d" "$CAUTION_HOME/$d.new.$$"
  if [ "$DRY" = 0 ]; then
    rm -rf "$CAUTION_HOME/$d.old.$$"
    [ -e "$CAUTION_HOME/$d" ] && mv "$CAUTION_HOME/$d" "$CAUTION_HOME/$d.old.$$"
    mv "$CAUTION_HOME/$d.new.$$" "$CAUTION_HOME/$d"
    rm -rf "$CAUTION_HOME/$d.old.$$"
    chmod -R u+rwX,go+rX "$CAUTION_HOME/$d"
  fi
  ok "payload: $d/"
done
[ -f "$SRC/VERSION" ] && run cp "$SRC/VERSION" "$CAUTION_HOME/VERSION"
if [ "$DRY" = 0 ]; then chmod +x "$CAUTION_HOME/bin/"* "$CAUTION_HOME/tools/"* 2>/dev/null || true; fi

if [ -d "$CAUTION_HOME/bin" ]; then
  for f in "$CAUTION_HOME/bin/"*; do
    [ -f "$f" ] || continue
    link="$PREFIX/bin/$(basename "$f")"
    if [ -e "$link" ] && [ ! -L "$link" ] && [ "$DRY" = 0 ]; then backup "$link"; fi
    run ln -sf "$f" "$link"
  done
  ok "cli linked"
fi

if [ "$DRY" = 0 ]; then
  "$CAUTION_HOME/bin/caution" apply
  ok "active config + cache seeded"
else
  printf '[dry] seed active config + cache\n'
fi

if [ "$OPT_PLUGINS" = 1 ] && [ "$DRY" = 0 ]; then
  mkdir -p "$CAUTION_HOME/plugins"
  for spec in \
    "zsh-autosuggestions|https://github.com/zsh-users/zsh-autosuggestions|v0.7.1" \
    "zsh-syntax-highlighting|https://github.com/zsh-users/zsh-syntax-highlighting|0.8.0"; do
    IFS='|' read -r name url ref <<EOF
$spec
EOF
    if [ -d "$CAUTION_HOME/plugins/$name/.git" ]; then
      if git -C "$CAUTION_HOME/plugins/$name" fetch --depth 1 origin "$ref" >/dev/null 2>&1 &&
         git -C "$CAUTION_HOME/plugins/$name" reset --hard FETCH_HEAD >/dev/null 2>&1; then
        ok "plugin updated: $name"
      else
        warn "plugin update failed: $name"
      fi
    else
      if git clone --depth 1 --branch "$ref" "$url" "$CAUTION_HOME/plugins/$name" >/dev/null 2>&1; then
        ok "plugin cloned: $name"
      else
        warn "plugin clone failed: $name"
      fi
    fi
  done
fi

zshrc="$HOME_DIR/.zshrc"
if [ "$DRY" = 0 ]; then
  if grep -q "$BLOCK_START" "$zshrc" 2>/dev/null; then
    backup "$zshrc"
    awk -v s="$BLOCK_START" -v e="$BLOCK_END" '
      $0==s { skip=1 } !skip { print } $0==e { skip=0 }
    ' "$zshrc" > "$zshrc.caution.tmp.$$"
    mv "$zshrc.caution.tmp.$$" "$zshrc"
  else
    backup "$zshrc"
  fi
  printf '%s\nsource "%s/config/caution.zsh"\n%s\n' "$BLOCK_START" "$CAUTION_HOME" "$BLOCK_END" >> "$zshrc"
  ok "zshrc wired"
else
  printf '[dry] wire zshrc\n'
fi

props="$HOME_DIR/.termux/termux.properties"
if [ "$DRY" = 0 ] && ! grep -q '^extra-keys' "$props" 2>/dev/null; then
  backup "$props"
  printf '# caution input row\n%s\n' "$KEYS" >> "$props"
  termux-reload-settings >/dev/null 2>&1 || true
  ok "extra keys staged"
fi

if [ "$DRY" = 0 ] && command -v chsh >/dev/null 2>&1; then
  if chsh -s zsh >/dev/null 2>&1; then ok "login shell: zsh"; else warn "run: chsh -s zsh"; fi
fi

printf '\ncaution design installed. open a new Termux session.\n'
