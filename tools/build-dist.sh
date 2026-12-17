#!/usr/bin/env bash
# caution design :: build single-file installer dist/caution-install.sh
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
OUT="$ROOT/dist/caution-install.sh"
STAGE="$(mktemp -d "${TMPDIR:-/tmp}/caution-dist.XXXXXX")"
trap 'rm -rf "$STAGE"' EXIT
mkdir -p "$STAGE/payload" "$ROOT/dist"
cp -R "$ROOT/install.sh" "$ROOT/uninstall.sh" "$ROOT/VERSION" "$ROOT/LICENSE" \
  "$ROOT/bin" "$ROOT/config" "$ROOT/tools" "$ROOT/tests" "$ROOT/fonts" "$STAGE/payload/"
tar -C "$STAGE/payload" -czf "$STAGE/payload.tgz" .
{
  printf '%s\n' '#!/usr/bin/env bash'
  printf '%s\n' '# caution design :: one-shot installer (self-contained payload)'
  printf '%s\n' 'set -euo pipefail'
  printf '%s\n' 'DIR="$(mktemp -d "${TMPDIR:-/tmp}/caution-install.XXXXXX")"'
  printf '%s\n' 'trap '\''rm -rf "$DIR"'\'' EXIT'
  printf '%s\n' 'base64 -d > "$DIR/payload.tgz" <<'\''CAUTION_PAYLOAD'\'''
  base64 "$STAGE/payload.tgz"
  printf '%s\n' 'CAUTION_PAYLOAD'
  printf '%s\n' 'tar -xzf "$DIR/payload.tgz" -C "$DIR"'
  printf '%s\n' 'bash "$DIR/install.sh" "$@"'
} > "$OUT"
chmod +x "$OUT"
printf 'built %s (%s bytes)\n' "$OUT" "$(wc -c < "$OUT" | tr -d ' ')"
