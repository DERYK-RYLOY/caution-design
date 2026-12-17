#!/usr/bin/env bash
# studio: interactive entry point, plain fallback, banner assets, pty smoke
set -uo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
pass=0; fail=0
ok() { pass=$((pass + 1)); printf '  ok   %s\n' "$1"; }
no() { fail=$((fail + 1)); printf '  FAIL %s\n' "$1" >&2; }
check() { if [ "$2" = yes ]; then ok "$1"; else no "$1"; fi; }

SB="$(mktemp -d "${TMPDIR:-/tmp}/caution-studio.XXXXXX")"
trap 'rm -rf "$SB"' EXIT
mkdir -p "$SB/home/bin" "$SB/home/config" "$SB/stub"
cp "$ROOT/bin/caution" "$SB/home/bin/caution"
cp "$ROOT/config/starship.toml" "$SB/home/config/starship.toml"
cp "$ROOT/config/themes.conf" "$SB/home/config/themes.conf"
cp "$ROOT/config/styles.conf" "$SB/home/config/styles.conf"
cp "$ROOT/config/icons.conf" "$SB/home/config/icons.conf"
cp "$ROOT"/config/banner*.ans "$SB/home/config/"
mkdir -p "$SB/home/config/banner-frames"
cp "$ROOT"/config/banner-frames/*.ans "$SB/home/config/banner-frames/"
cp "$ROOT/VERSION" "$SB/home/VERSION"
chmod +x "$SB/home/bin/caution"
for t in starship zoxide fzf; do
  printf '%s\n' '#!/usr/bin/env bash' 'printf "%s\n" "stub $1"' > "$SB/stub/$t"
  chmod +x "$SB/stub/$t"
done
printf '%s\n' '#!/usr/bin/env bash' 'printf "%s\n" "$*" >> "'"$SB"'/stub/url.log"' > "$SB/stub/termux-open-url"
chmod +x "$SB/stub/termux-open-url"
CAUTION="$SB/home/bin/caution"
export CAUTION_HOME="$SB/home"
export PATH="$SB/stub:$PATH"

out="$("$CAUTION" < /dev/null 2>&1)"
case "$out" in *"caution design"*) yes=yes ;; *) yes=no ;; esac
check "bare non-tty prints home card" "$yes"
case "$out" in *"theme"*"gruvbox"*) yes=yes ;; *) yes=no ;; esac
check "home card shows theme" "$yes"
case "$out" in *"open the studio"*) yes=yes ;; *) yes=no ;; esac
check "home card points at studio" "$yes"

out="$("$CAUTION" studio < /dev/null 2>&1)"
case "$out" in *"open the studio"*) yes=yes ;; *) yes=no ;; esac
check "studio alias falls back without tty" "$yes"

out="$("$CAUTION" help 2>&1)"
case "$out" in *"interactive studio"*) yes=yes ;; *) yes=no ;; esac
check "help lists studio" "$yes"
case "$out" in *"studio|menu|ui"*) yes=yes ;; *) yes=no ;; esac
check "help lists studio aliases" "$yes"

for spec in "banner-xs.ans 4 34" "banner-sm.ans 5 46" "banner.ans 6 56" "banner-lg.ans 7 64"; do
  set -- $spec
  f="$SB/home/config/$1"
  rows="$(wc -l < "$f" | tr -d ' ')"
  check "$1 present with $2 rows" "$([ -s "$f" ] && [ "$rows" = "$2" ] && echo yes || echo no)"
  check "$1 keeps truecolor blocks" "$(grep -q $'\033\[38;2;' "$f" && echo yes || echo no)"
done

frames="$(find "$SB/home/config/banner-frames" -name '*.ans' -size +0c | wc -l | tr -d ' ')"
check "32 shimmer frames present" "$([ "$frames" = 32 ] && echo yes || echo no)"
for v in xs sm base lg; do
  miss=0
  for i in 1 2 3 4 5 6 7 8; do [ -s "$SB/home/config/banner-frames/$v-$i.ans" ] || miss=1; done
  check "shimmer frames complete: $v" "$([ "$miss" = 0 ] && echo yes || echo no)"
done

out="$("$CAUTION" support --print 2>&1)"
case "$out" in *256780344722*) yes=yes ;; *) yes=no ;; esac
check "support card shows MoMo" "$yes"
case "$out" in *bc1q7nqhrrj8k0w3ec34u5ghngmxjc634wy3rmxv3h*) yes=yes ;; *) yes=no ;; esac
check "support card shows BTC" "$yes"
case "$out" in *TLVtQLjwZUhV5NiR6EYX451JcWfKpoErYM*) yes=yes ;; *) yes=no ;; esac
check "support card shows USDT" "$yes"
case "$out" in *caution-design/blob/main/SUPPORT.md*) yes=yes ;; *) yes=no ;; esac
check "support card links repo SUPPORT" "$yes"
case "$out" in *"opening in browser"*) yes=no ;; *) yes=yes ;; esac
check "support --print never opens a browser" "$yes"

out="$("$CAUTION" help 2>&1)"
case "$out" in *"support the work"*) yes=yes ;; *) yes=no ;; esac
check "help lists support command" "$yes"

if command -v python3 >/dev/null 2>&1 || command -v python >/dev/null 2>&1; then
  PY="$(command -v python3 || command -v python)"
  "$PY" - "$CAUTION" <<'PY' > "$SB/pty.out" 2>&1
import os, pty, fcntl, termios, struct, time, select, re, sys, signal

binpath = sys.argv[1]
pid, fd = pty.fork()
if pid == 0:
    os.environ['TERM'] = 'xterm-256color'
    os.environ['COLORTERM'] = 'truecolor'
    os.environ.pop('CAUTION_HOME', None)
    os.environ['CAUTION_HOME'] = os.path.dirname(os.path.dirname(binpath))
    os.execvp('bash', ['bash', binpath])
fcntl.ioctl(fd, termios.TIOCSWINSZ, struct.pack('HHHH', 25, 64, 0, 0))

def pump(seconds):
    out = b''
    end = time.time() + seconds
    while time.time() < end:
        r, _, _ = select.select([fd], [], [], 0.05)
        if not r:
            continue
        try:
            d = os.read(fd, 65536)
        except OSError:
            break
        if not d:
            break
        if b'\x1b[6n' in d:
            os.write(fd, b'\x1b[25;64R')
        out += d
    return out

raw = pump(2.5)
txt = re.sub(r'\x1b\[[0-9;?]*[A-Za-z]', '', raw.decode('utf-8', 'replace'))
print('HOME' if 'design studio' in txt else 'NOHOME')
print('MENU' if 'theme' in txt and 'stripes' in txt else 'NOMENU')
print('SUPPORT' if 'tip the bench' in txt else 'NOSUPPORT')
os.write(fd, b'm')
pump(0.5)
os.write(fd, b'j')
txt2 = re.sub(r'\x1b\[[0-9;?]*[A-Za-z]', '', pump(0.8).decode('utf-8', 'replace'))
print('MOVED' if 'style' in txt2 else 'NOMOVE')
os.write(fd, b'q')
pump(0.8)
try:
    os.close(fd)
except OSError:
    pass
try:
    os.kill(pid, signal.SIGKILL)
except OSError:
    pass
try:
    os.waitpid(pid, 0)
except OSError:
    pass
PY
  check "pty studio draws home" "$(grep -q '^HOME$' "$SB/pty.out" && echo yes || echo no)"
  check "pty studio draws menu" "$(grep -q '^MENU$' "$SB/pty.out" && echo yes || echo no)"
  check "pty studio shows support row" "$(grep -q '^SUPPORT$' "$SB/pty.out" && echo yes || echo no)"
  check "pty studio reacts to keys" "$(grep -q '^MOVED$' "$SB/pty.out" && echo yes || echo no)"
  check "pty studio support hotkey opens SUPPORT page" "$(grep -q 'caution-design/blob/main/SUPPORT.md' "$SB/stub/url.log" 2>/dev/null && echo yes || echo no)"
fi

printf '  [studio] %d passed · %d failed\n' "$pass" "$fail"
[ "$fail" -eq 0 ]
