#!/usr/bin/env bash
# features: 45 themes, 30 styles, clock toggle (off by default), dir modes, duration, theme recolour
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
cp "$ROOT/config/icons.conf" "$SB/home/config/icons.conf"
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

icon_glyph() { awk -F'|' -v id="$1" '$1==id{print $3; exit}' "$SB/home/config/icons.conf"; }
default_icon="$(icon_glyph shield-lock)"
check "default icon shield-lock in username format" "$(grep -q 'icon=shield-lock' "$SB/home/active/starship.toml" && grep -qF "format = '[ $default_icon \$user ](\$style)'" "$SB/home/active/starship.toml" && echo yes || echo no)"
check "15 icons + off listed" "$([ "$(run icons | tail -n +2 | wc -l | tr -d ' ')" -eq 16 ] && echo yes || echo no)"

icons_ok=yes; glyph_ok=yes
while IFS='|' read -r iid iname iglyph inf icat; do
  [ -n "$iid" ] || continue
  run icon "$iid" >/dev/null 2>&1 || { icons_ok=no; break; }
  grep -q "icon=$iid" "$SB/home/active/starship.toml" || { icons_ok=no; break; }
  grep -qF "format = '[ $iglyph \$user ](\$style)'" "$SB/home/active/starship.toml" || { glyph_ok=no; break; }
done < "$SB/home/config/icons.conf"
check "every icon applies" "$icons_ok"
check "every icon glyph precedes username in pill" "$glyph_ok"

run icon "Secret Agent" >/dev/null 2>&1
check "icon by name resolves secret-agent" "$(grep -q 'icon=secret-agent' "$SB/home/active/starship.toml" && echo yes || echo no)"
run icon nf-md-radar >/dev/null 2>&1
check "icon by nf name resolves radar" "$(grep -q 'icon=radar' "$SB/home/active/starship.toml" && echo yes || echo no)"
run icon off >/dev/null 2>&1
check "icon off removes glyph from user pill" "$(grep -q 'icon=off' "$SB/home/active/starship.toml" && grep -qF "format = '[ \$user ](\$style)'" "$SB/home/active/starship.toml" && echo yes || echo no)"
if run icon no-such-icon >/dev/null 2>&1; then check "bad icon rejected" no; else ok "bad icon rejected"; fi

run icon ninja >/dev/null 2>&1
run theme dracula >/dev/null 2>&1
check "theme switch keeps icon" "$(grep -q 'theme=dracula' "$SB/home/active/starship.toml" && grep -q 'icon=ninja' "$SB/home/active/starship.toml" && echo yes || echo no)"
run icon shield-lock >/dev/null 2>&1
check "icon switch keeps theme" "$(grep -q 'theme=dracula' "$SB/home/active/starship.toml" && grep -q 'icon=shield-lock' "$SB/home/active/starship.toml" && echo yes || echo no)"
run theme gruvbox >/dev/null 2>&1

check "45 themes listed" "$([ "$(run themes | tail -n +2 | wc -l | tr -d ' ')" -eq 45 ] && echo yes || echo no)"
check "30 styles listed" "$([ "$(run styles | tail -n +2 | wc -l | tr -d ' ')" -eq 30 ] && echo yes || echo no)"

themes_ok=yes
while IFS='|' read -r tid _rest; do
  [ -n "$tid" ] || continue
  run theme "$tid" >/dev/null 2>&1 || { themes_ok=no; break; }
  grep -q "^# theme=$tid " "$SB/home/active/starship.toml" || { themes_ok=no; break; }
done < "$SB/home/config/themes.conf"
check "every theme applies" "$themes_ok"

new_themes() { tail -n 15 "$SB/home/config/themes.conf"; }
recolor_ok=yes
while IFS='|' read -r tid _title accent accent2 bg1 fg0 green red; do
  [ -n "$tid" ] || continue
  run theme "$tid" >/dev/null 2>&1 || { recolor_ok=no; break; }
  [ "$(active_field palettes.caution accent)" = "accent = \"$accent\"" ] || { recolor_ok=no; break; }
  [ "$(active_field palettes.caution accent2)" = "accent2 = \"$accent2\"" ] || { recolor_ok=no; break; }
  [ "$(active_field palettes.caution bg1)" = "bg1 = \"$bg1\"" ] || { recolor_ok=no; break; }
  [ "$(active_field palettes.caution fg0)" = "fg0 = \"$fg0\"" ] || { recolor_ok=no; break; }
  [ "$(active_field palettes.caution green)" = "green = \"$green\"" ] || { recolor_ok=no; break; }
  [ "$(active_field palettes.caution red)" = "red = \"$red\"" ] || { recolor_ok=no; break; }
done < <(new_themes)
check "15 new themes rewrite full palette" "$recolor_ok"

run theme ember-pit >/dev/null 2>&1
fmt_line="$(sed -n 's/^format = //p' "$SB/home/active/starship.toml")"
check "bar format binds palette roles" "$(grep -qF 'fg:accent bg:accent2' <<< "$fmt_line" && grep -qF 'fg:accent2 bg:bg1' <<< "$fmt_line" && grep -qF 'fg:green bg:red' <<< "$fmt_line" && ! grep -qE '#[0-9a-fA-F]{6}' <<< "$fmt_line" && echo yes || echo no)"
check "no git status module in active config" "$(! grep -q 'git_status' "$SB/home/active/starship.toml" && echo yes || echo no)"
check "branch renders icon only" "$(grep -qF 'symbol = ""' "$SB/home/active/starship.toml" && grep -qF '$symbol' "$SB/home/active/starship.toml" && ! grep -q '\$branch' "$SB/home/active/starship.toml" && echo yes || echo no)"

if [ -n "$STARSHIP_BIN" ]; then
  render_active() { (cd "$SB/home" && STARSHIP_SHELL=zsh STARSHIP_CONFIG="$SB/home/active/starship.toml" "$STARSHIP_BIN" prompt --path "$SB/home" --status 0 2>/dev/null); }
  rgb_bg() { local h="${1#\#}"; printf '48;2;%d;%d;%d' "$((16#${h:0:2}))" "$((16#${h:2:2}))" "$((16#${h:4:2}))"; }
  run theme gruvbox >/dev/null 2>&1
  base_render="$(render_active)"
  check "gruvbox render carries theme accent and red stripe" "$(grep -qF '48;2;214;93;14' <<< "$base_render" && grep -qF '48;2;204;36;29' <<< "$base_render" && echo yes || echo no)"
  plain_base="$(printf '%s' "$base_render" | sed -e 's/\x1b\[[0-9;]*m//g')"
  check "rendered user pill shows icon glyph" "$(grep -qF "$default_icon" <<< "$plain_base" && echo yes || echo no)"
  render_ok=yes; distinct_ok=yes
  while IFS='|' read -r tid _title accent accent2 bg1 fg0 green red; do
    [ -n "$tid" ] || continue
    run theme "$tid" >/dev/null 2>&1 || { render_ok=no; break; }
    out="$(render_active)"
    for h in "$accent" "$accent2" "$green" "$red" "$fg0" "$bg1"; do
      grep -qF "$(rgb_bg "$h")" <<< "$out" || { render_ok=no; break 2; }
    done
    [ "$out" != "$base_render" ] || distinct_ok=no
  done < <(new_themes)
  check "new themes paint every bar + stripe color" "$render_ok"
  check "each theme switch changes rendered prompt" "$distinct_ok"
  run theme gruvbox >/dev/null 2>&1
  check "theme switch back restores gruvbox render" "$([ "$(render_active)" = "$base_render" ] && echo yes || echo no)"
fi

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
check "settings prints icon" "$(run settings | grep -q '^ICON=shield-lock$' && echo yes || echo no)"
printf '\n[features] %d passed · %d failed\n' "$pass" "$fail"
[ "$fail" -eq 0 ]
