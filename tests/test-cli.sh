#!/usr/bin/env bash
# CLI apply + cache seeding, shell syntax
set -uo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
pass=0; fail=0
ok() { pass=$((pass+1)); printf '  ok   %s\n' "$1"; }
no() { fail=$((fail+1)); printf '  FAIL %s\n' "$1" >&2; }
check() { if [ "$2" = yes ]; then ok "$1"; else no "$1"; fi; }

SB="$(mktemp -d "${TMPDIR:-/tmp}/caution-cli.XXXXXX")"
trap 'rm -rf "$SB"' EXIT
mkdir -p "$SB/home/bin" "$SB/home/config" "$SB/home/tools" "$SB/stub"
cp "$ROOT/bin/caution" "$SB/home/bin/caution"
cp "$ROOT/config/starship.toml" "$SB/home/config/starship.toml"
cp "$ROOT/config/themes.conf" "$SB/home/config/themes.conf"
cp "$ROOT/config/styles.conf" "$SB/home/config/styles.conf"
cp "$ROOT/config/icons.conf" "$SB/home/config/icons.conf"
cp "$ROOT/VERSION" "$SB/home/VERSION"
chmod +x "$SB/home/bin/caution"
for t in starship zoxide fzf; do
  cat > "$SB/stub/$t" <<EOF
#!/usr/bin/env bash
if [ "\$1" = init ] || [ "\$1" = --zsh ]; then
  printf '%s\\n' '# stub init' 'PROMPT="\$(starship prompt)"' 'RPROMPT="\$(starship prompt --right)"' 'PROMPT2="\$(starship prompt --continuation)"'
fi
exit 0
EOF
  chmod +x "$SB/stub/$t"
done
PATH="$SB/stub:$PATH" CAUTION_HOME="$SB/home" bash "$SB/home/bin/caution" apply >/dev/null
check "active config built" "$([ -s "$SB/home/active/starship.toml" ] && echo yes || echo no)"
check "active config carries default icon" "$(grep -q 'icon=shield-lock' "$SB/home/active/starship.toml" && grep -qF "format = '[ $(awk -F'|' '$1=="shield-lock"{print $3; exit}' "$SB/home/config/icons.conf") \$user ](\$style)'" "$SB/home/active/starship.toml" && echo yes || echo no)"
for t in starship zoxide fzf; do
  check "cache seeded: $t" "$([ -s "$SB/home/cache/$t.zsh" ] && echo yes || echo no)"
  check "cache header: $t" "$(head -1 "$SB/home/cache/$t.zsh" | grep -q '^# caution-cache v1 ' && echo yes || echo no)"
done
warm_out="$(PATH="$SB/stub:$PATH" CAUTION_HOME="$SB/home" bash "$SB/home/bin/caution" apply)"
check "warm apply reuses cached init scripts" "$(! grep -q 'cache:' <<< "$warm_out" && echo yes || echo no)"
check "no right prompt call" "$(grep -q 'RPROMPT' "$SB/home/cache/starship.zsh" && echo no || echo yes)"
check "static continuation" "$(grep -q '↳' "$SB/home/cache/starship.zsh" && echo yes || echo no)"
if command -v zsh >/dev/null 2>&1; then
  check "shell syntax" "$(zsh -n "$ROOT/config/caution.zsh" 2>/dev/null && echo yes || echo no)"
fi
check "version" "$([ "$(CAUTION_HOME="$SB/home" bash "$SB/home/bin/caution" version)" = 1.0.0 ] && echo yes || echo no)"
mkdir -p "$SB/linkdir"
ln -sf "$SB/home/bin/caution" "$SB/linkdir/caution"
check "home resolves through symlink" "$([ "$(PATH="$SB/stub:$PATH" bash "$SB/linkdir/caution" version)" = 1.0.0 ] && echo yes || echo no)"
printf '\n[cli] %d passed · %d failed\n' "$pass" "$fail"
[ "$fail" -eq 0 ]
