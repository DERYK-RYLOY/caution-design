#!/usr/bin/env bash
set -uo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
rc=0
for f in "$ROOT"/install.sh "$ROOT"/uninstall.sh "$ROOT"/bin/* "$ROOT"/tools/*.sh "$ROOT"/tests/*.sh; do
  [ -f "$f" ] || continue
  bash -n "$f" || rc=1
done
if command -v zsh >/dev/null 2>&1; then
  for f in "$ROOT"/config/*.zsh; do zsh -n "$f" || rc=1; done
fi
if command -v shellcheck >/dev/null 2>&1; then
  shellcheck --shell=bash --severity=style --color=never \
    "$ROOT"/install.sh "$ROOT"/uninstall.sh "$ROOT"/bin/* "$ROOT"/tools/*.sh "$ROOT"/tests/*.sh || rc=1
fi
[ "$rc" -eq 0 ] && printf 'lint clean\n' || printf 'lint failed\n'
exit "$rc"
