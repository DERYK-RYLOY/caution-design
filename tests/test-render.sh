#!/usr/bin/env bash
# real starship render checks for the caution design ribbon
set -uo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
STARSHIP_BIN="${STARSHIP:-}"
if [ -z "$STARSHIP_BIN" ] && command -v starship >/dev/null 2>&1; then STARSHIP_BIN="$(command -v starship)"; fi
if [ -z "$STARSHIP_BIN" ]; then
  if [ "${REQUIRE_STARSHIP:-0}" = 1 ]; then printf 'starship missing\n' >&2; exit 1; fi
  printf 'skip: starship unavailable\n'; exit 0
fi
pass=0; fail=0
ok() { pass=$((pass+1)); printf '  ok   %s\n' "$1"; }
no() { fail=$((fail+1)); printf '  FAIL %s\n' "$1" >&2; }
check() { if [ "$2" = yes ]; then ok "$1"; else no "$1"; fi; }

SB="$(mktemp -d "${TMPDIR:-/tmp}/caution-render.XXXXXX")"
trap 'rm -rf "$SB"' EXIT
mkdir -p "$SB/home" "$SB/repo"
cp "$ROOT/config/starship.toml" "$SB/home/starship.toml"
host() {
  if command -v cygpath >/dev/null 2>&1 && [[ "$(uname -s)" == MINGW* || "$(uname -s)" == MSYS* ]]; then cygpath -m "$1"; else printf '%s' "$1"; fi
}
render() {
  (cd "$1" && STARSHIP_SHELL=zsh STARSHIP_CONFIG="$(host "$SB/home/starship.toml")" \
    "$STARSHIP_BIN" prompt --path "$(host "$1")" --status 0 2>"$SB/err")
}
LEFT="$(printf '\356\202\266')"; RIGHT="$(printf '\356\202\264')"; ARROW="$(printf '\356\202\260')"
BRANCH="$(printf '\356\202\240')"
out="$(render "$SB/home")"
err="$(cat "$SB/err")"
check "render clean" "$([ -z "$err" ] && echo yes || echo no)"
ICON_GLYPH="$(awk -F'|' '$1=="shield-lock"{print $3; exit}' "$ROOT/config/icons.conf")"
plain_home="$(printf '%s' "$out" | sed -e 's/\x1b\[[0-9;]*m//g')"
check "user pill icon shown once" "$([ "$(grep -oF "$ICON_GLYPH" <<< "$plain_home" | wc -l | tr -d ' ')" -eq 1 ] && echo yes || echo no)"
lines="$(printf '%s\n' "$out" | wc -l | tr -d ' ')"
check "two prompt lines" "$([ "$lines" -eq 2 ] && echo yes || echo no)"
l="$(printf '%s' "$out" | { grep -oF "$LEFT" || true; } | wc -l | tr -d ' ')"
r="$(printf '%s' "$out" | { grep -oF "$RIGHT" || true; } | wc -l | tr -d ' ')"
a="$(printf '%s' "$out" | { grep -oF "$ARROW" || true; } | wc -l | tr -d ' ')"
check "one left cap" "$([ "$l" -eq 1 ] && echo yes || echo no)"
check "one right cap" "$([ "$r" -eq 1 ] && echo yes || echo no)"
check "left end is fg-only geometry (no pasted arc)" "$(printf '%s' "$out" | grep -q '48;2;214;93;14;38;2;0;0;0' && echo no || echo yes)"
check "two pill chevrons + six stripe chevrons at home" "$([ "$a" -eq 8 ] && echo yes || echo no)"
check "no decorative blue band" "$(printf '%s' "$out" | grep -q '69;133;136' && echo no || echo yes)"
check "no decorative aqua band" "$(printf '%s' "$out" | grep -q '104;157;106' && echo no || echo yes)"

if (cd "$SB/repo" && git init -q && git symbolic-ref HEAD refs/heads/main &&
    printf seed > seed.txt && git add seed.txt &&
    git -c user.email=caution@local -c user.name=caution commit -q -m init) >/dev/null 2>&1; then
  printf 'dirty\n' >> "$SB/repo/seed.txt"
  printf 'extra\n' > "$SB/repo/extra.txt"
  out="$(render "$SB/repo")"; err="$(cat "$SB/err")"
  check "repo render clean" "$([ -z "$err" ] && echo yes || echo no)"
  check "git branch icon shown" "$(printf '%s' "$out" | grep -qF "$BRANCH" && echo yes || echo no)"
  plain="$(printf '%s' "$out" | sed -e 's/\x1b\[[0-9;]*m//g')"
  check "branch icon replaces branch word" "$(grep -qF "$BRANCH" <<< "$plain" && ! grep -q 'main' <<< "$plain" && echo yes || echo no)"
  check "dirty repo hides git status counts" "$(! grep -qE '[!+↑↓×~]' <<< "$plain" && echo yes || echo no)"
  a="$(printf '%s' "$out" | { grep -oF "$ARROW" || true; } | wc -l | tr -d ' ')"
  check "two pill chevrons + six stripe chevrons in repo" "$([ "$a" -eq 8 ] && echo yes || echo no)"
else
  ok "repo render skipped (git unavailable)"
fi
out="$(STARSHIP_SHELL=zsh STARSHIP_CONFIG="$(host "$SB/home/starship.toml")" "$STARSHIP_BIN" prompt --path "$(host "$SB/home")" --status 127 2>"$SB/err")"
check "status 127 clean" "$([ -z "$(cat "$SB/err")" ] && echo yes || echo no)"
printf '\n[render] %d passed · %d failed\n' "$pass" "$fail"
[ "$fail" -eq 0 ]
