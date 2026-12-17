#!/usr/bin/env bash
# features: themes, 30 styles, clock toggle (off by default), dir modes, duration
set -uo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
STARSHIP_BIN="${STARSHIP:-}"
if [ -z "$STARSHIP_BIN" ] && command -v starship >/dev/null 2>&1; then STARSHIP_BIN="$(command -v starship)"; fi
pass=0; fail=0
ok() { pass=$((pass + 1)); printf '  ok   %s\n' "$1"; }
no() { fail=$((fail + 1)); printf '  FAIL %s\n' "$1" >&2; }
check() { if [ "$2" = yes ]; then ok "$1"; else no "$1"; fi; }

SB="$(mktemp -d "${TMPDIR:-/tmp}/caution-feat.XXXXXX")"
trap 'rm -rf "$SB"' EXIT
mkdir -p "$SB/home/bin" "$SB/home/config" "$SB/stub"
cp "$ROOT/bin/caution" "$SB/home/bin/caution"
cp "$ROOT/config/starship.toml" "$SB/home/config/starship.toml"
cp "$ROOT/config/themes.conf" "$SB/home/config/themes.conf"
cp "$ROOT/config/styles.conf" "$SB/home/config/styles.conf"
cp "$ROOT/VERSION" "$SB/home/VERSION"
chmod +x "$SB/home/bin/caution"
for t in starship zoxide fzf; do
  printf '%s\n' '#!/usr/bin/env bash' '# stub init' 'PROMPT="stub"' > "$SB/stub/$t"
  chmod +x "$SB/stub/$t"
done
C="$SB/home/bin/caution"
run() { PATH="$SB/stub:$PATH" CAUTION_HOME="$SB/home" bash "$C" "$@"; }
active_field() { awk -v sec="$1" -v key="$2" '$0=="["sec"]"{f=1;next} /^\[/{f=0} f&&index($0,key)==1{print;exit}' "$SB/home/active/starship.toml"; }

run apply >/dev/null 2>&1
check "default clock off" "$(grep -q 'disabled = true' <<< "$(active_field time disabled)" && echo yes || echo no)"
check "default theme gruvbox" "$(grep -q 'theme=gruvbox style=1(classic) clock=off dir=name' "$SB/home/active/starship.toml" && echo yes || echo no)"
check "default dir name mode" "$(grep -q 'truncation_symbol = ""' "$SB/home/active/starship.toml" && echo yes || echo no)"

run clock on >/dev/null 2>&1
check "clock on enables time" "$(grep -q 'disabled = false' <<< "$(active_field time disabled)" && echo yes || echo no)"
run clock off >/dev/null 2>&1
check "clock off disables time" "$(grep -q 'disabled = true' <<< "$(active_field time disabled)" && echo yes || echo no)"

run duration off >/dev/null 2>&1
check "duration off disables module" "$(grep -q 'disabled = true' <<< "$(active_field cmd_duration disabled)" && echo yes || echo no)"
run duration on >/dev/null 2>&1

CHEV="$(printf '\356\202\260')"
count_chev() { { grep -oF "$CHEV" "$SB/home/active/starship.toml" || true; } | wc -l | tr -d ' '; }
check "default 5 ribbon bands + return + 2 pill chevrons" "$([ "$(count_chev)" -eq 8 ] && echo yes || echo no)"
check "ribbon bands cycle theme colors once each" "$(grep -qF "](fg:bg1 bg:accent)" "$SB/home/active/starship.toml" && grep -qF "](fg:accent bg:accent2)" "$SB/home/active/starship.toml" && grep -qF "](fg:fg0 bg:bg1)" "$SB/home/active/starship.toml" && echo yes || echo no)"
run stripes off >/dev/null 2>&1
check "stripes off leaves only pill chevrons" "$([ "$(count_chev)" -eq 2 ] && echo yes || echo no)"
run stripes 3 >/dev/null 2>&1
check "stripes 3 gives 3 bands + return" "$([ "$(count_chev)" -eq 6 ] && echo yes || echo no)"
run stripes on >/dev/null 2>&1
check "stripes on restores 5 bands" "$([ "$(count_chev)" -eq 8 ] && echo yes || echo no)"

check "30 themes listed" "$([ "$(run themes | tail -n +2 | wc -l | tr -d ' ')" -eq 30 ] && echo yes || echo no)"
check "30 styles listed" "$([ "$(run styles | tail -n +2 | wc -l | tr -d ' ')" -eq 30 ] && echo yes || echo no)"

themes_ok=yes
while IFS='|' read -r tid _rest; do
  [ -n "$tid" ] || continue
  run theme "$tid" >/dev/null 2>&1 || { themes_ok=no; break; }
  grep -q "^# theme=$tid " "$SB/home/active/starship.toml" || { themes_ok=no; break; }
done < "$SB/home/config/themes.conf"
check "every theme applies" "$themes_ok"

run theme dracula >/dev/null 2>&1
check "dracula accent" "$(grep -q 'accent = "#ff79c6"' "$SB/home/active/starship.toml" && echo yes || echo no)"
if run theme no-such-theme >/dev/null 2>&1; then check "bad theme rejected" no; else ok "bad theme rejected"; fi
run theme gruvbox >/dev/null 2>&1

styles_ok=yes
render_ok=yes
for sid in $(seq 1 30); do
  run style "$sid" >/dev/null 2>&1 || { styles_ok=no; break; }
  grep -q "^# theme=gruvbox style=$sid(" "$SB/home/active/starship.toml" || { styles_ok=no; break; }
  if [ -n "$STARSHIP_BIN" ]; then
    if ! (cd "$SB/home" && STARSHIP_SHELL=zsh STARSHIP_CONFIG="$SB/home/active/starship.toml" \
        "$STARSHIP_BIN" prompt --path "$SB/home" --status 0 >/dev/null 2>"$SB/err") || [ -s "$SB/err" ]; then
      render_ok=no; break
    fi
  fi
done
check "every style applies" "$styles_ok"
if [ -n "$STARSHIP_BIN" ]; then check "every style renders clean" "$render_ok"; fi

run style power-chevron >/dev/null 2>&1
check "style by name resolves id 7" "$(grep -q 'style=7(' "$SB/home/active/starship.toml" && echo yes || echo no)"
run style 14 >/dev/null 2>&1
check "style 14 square caps" "$(grep -q '▐' "$SB/home/active/starship.toml" && echo yes || echo no)"
run style 27 >/dev/null 2>&1
check "style 27 wrappers" "$(grep -q '«' "$SB/home/active/starship.toml" && echo yes || echo no)"
if run style 99 >/dev/null 2>&1; then check "bad style rejected" no; else ok "bad style rejected"; fi
run style 1 >/dev/null 2>&1

run dir smart >/dev/null 2>&1
check "dir smart uses ellipsis" "$(grep -q 'truncation_symbol = "…/"' "$SB/home/active/starship.toml" && echo yes || echo no)"
run dir full >/dev/null 2>&1
check "dir full keeps whole path" "$(grep -q 'truncation_length = 999' "$SB/home/active/starship.toml" && echo yes || echo no)"
run dir name >/dev/null 2>&1
if [ -n "$STARSHIP_BIN" ]; then
  out="$(cd "$SB/home" && STARSHIP_SHELL=zsh STARSHIP_CONFIG="$SB/home/active/starship.toml" "$STARSHIP_BIN" prompt --path "$SB/home" --status 0 2>/dev/null | sed -e 's/\x1b\[[0-9;]*m//g')"
  check "directory name visible" "$(grep -q ' home ' <<< "$out" && echo yes || echo no)"
  run clock on >/dev/null 2>&1
  out="$(cd "$SB/home" && STARSHIP_SHELL=zsh STARSHIP_CONFIG="$SB/home/active/starship.toml" "$STARSHIP_BIN" prompt --path "$SB/home" --status 0 2>/dev/null | sed -e 's/\x1b\[[0-9;]*m//g')"
  check "clock shows HH:MM when on" "$(grep -qE ' [0-2][0-9]:[0-5][0-9] ' <<< "$out" && echo yes || echo no)"
  run clock off >/dev/null 2>&1
  out="$(cd "$SB/home" && STARSHIP_SHELL=zsh STARSHIP_CONFIG="$SB/home/active/starship.toml" "$STARSHIP_BIN" prompt --path "$SB/home" --status 0 2>/dev/null | sed -e 's/\x1b\[[0-9;]*m//g')"
  check "no clock by default" "$(grep -qE '[0-2][0-9]:[0-5][0-9]' <<< "$out" && echo no || echo yes)"
fi

check "settings prints state" "$(run settings | grep -q '^CLOCK=off$' && echo yes || echo no)"
printf '\n[features] %d passed · %d failed\n' "$pass" "$fail"
[ "$fail" -eq 0 ]
