<div align="center">

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="assets/brand/caution-hero.png">
  <source media="(prefers-color-scheme: light)" srcset="assets/brand/caution-hero-light.png">
  <img src="assets/brand/caution-hero.png" alt="CAUTION — hand-painted white wordmark with a chevron ribbon" width="100%">
</picture>

### The caution prompt for Termux.

Hand-painted truecolor wordmark. Real rounded ribbon pills. A full interactive studio.
45 themes · 30 styles · 15 user-pill icons · live `starship prompt` preview · one command to install.

[![Install](https://img.shields.io/badge/INSTALL-one_command-E8B93A?style=for-the-badge&labelColor=1a1a1a)](#one-command-install)
[![Version](https://img.shields.io/badge/VERSION-1.0.0-2A9D8F?style=for-the-badge&labelColor=1a1a1a)](VERSION)
[![License](https://img.shields.io/badge/LICENSE-MIT_+_OFL-3DA639?style=for-the-badge&labelColor=1a1a1a)](LICENSE)
[![Support](https://img.shields.io/badge/%E2%9D%A4_SUPPORT-MOMO_|_BTC_|_USDT-FFCC00?style=for-the-badge&labelColor=1a1a1a)](SUPPORT.md)
[![Star](https://img.shields.io/badge/%E2%AD%90_STAR-this_repo-181717?style=for-the-badge&logo=github&logoColor=white)](https://github.com/DERYK-RYLOY/caution-design/stargazers)

</div>

---

## One-command install

On any Termux phone, paste one line:

```bash
curl -fsSL https://raw.githubusercontent.com/DERYK-RYLOY/caution-design/main/install.sh | bash
```

It bootstraps itself from this repository and sets up everything:

- installs `starship`, `zsh`, `fzf`, `git`, `curl`, `zoxide`, `termux-api`
- stages the bundled JetBrains Mono Nerd Font (`~/.termux/font.ttf`)
- deploys `config/`, `bin/`, `tools/` to `~/.config/caution` and links `caution` into `$PREFIX/bin`
- builds the active config from your settings and seeds the cached init scripts
- clones pinned `zsh-autosuggestions` and `zsh-syntax-highlighting`
- wires the managed block in `~/.zshrc`, adds the two-row extra-keys bar, sets zsh as login shell
- keeps existing `settings.conf` across upgrades

Open a new Termux session and run `caution`.

<details>
<summary><b>Other install routes and flags</b></summary>

```bash
bash install.sh                         # from a checkout
bash tools/build-dist.sh                # build offline dist/caution-install.sh (payload embedded)
bash caution-install.sh                 # run the offline build on the phone
curl -fsSL <raw install.sh> | bash -s -- --skip-update --no-plugins
```

Installer flags: `--skip-update --no-font --no-plugins --dry-run --force -h`.
`CAUTION_URL` can point at any git URL or `.tar.gz` of the repo.

</details>

---

## The studio

Bare `caution` opens the full-screen studio in a terminal; in pipes and scripts it
prints the same state as a plain home card. `caution studio`, `caution menu`,
`caution ui` are aliases.

<div align="center">

<img src="assets/shots/studio-home.png" alt="caution studio — home screen with CAUTION wordmark, LOOK / BAR / SYSTEM menu and live prompt preview" width="44%">
&nbsp;
<img src="assets/shots/landscape-wide.png" alt="caution studio — landscape two-column layout" width="52%">

**Home, portrait** — floating CAUTION banner, live preview, support row.
**Landscape** — two-column layout for short screens.

</div>

- **Floating wordmark banner.** "CAUTION" is painted in white dry-brush capitals over
  a seven-band chevron ribbon (amber · slate · orange · gold · olive · red · cream).
  Rendered in truecolor half blocks from four widths — 34 / 46 / 56 / 64 columns —
  picked by terminal size. Ink only: empty cells emit no background, so the
  wordmark floats on your terminal with no plate behind it.
- **Living texture.** A soft golden sheen sweeps across the white paint and the
  ribbon flashes toward white as it passes, on open and every few idle seconds.
  Eight pre-baked truecolor frames per size — no animation daemon, no flicker cost
  between sweeps.
- **Three sections, one grid.** `LOOK` (theme, style, icon), `BAR` (clock,
  duration, dir, stripes), `SYSTEM` (preview, apply, doctor, support, quit).
  Each row shows its value and a symbol hint (`‹ ›` cycle, `run`, `write`,
  `check`, `tip`, `q`).
- **Keys.** `↑↓` / `j k` move · `←→` / `h l` cycle the selected value in place
  and apply immediately · `Enter` opens a picker or runs a row · hotkeys
  `t s i c u d r p a x m q`.
- **Pickers.** Theme, style and icon pickers scroll the full list. Theme rows
  carry 5 swatches of the palette; every picker shows the live `starship
  prompt` preview of the highlighted candidate. `Enter` applies the candidate
  and stays open (toast: `applied · <id>`), `Esc` / `q` goes back. `PgUp` /
  `PgDn`, `Home` / `End`, `g` / `G` jump.
- **Layouts adapt.** Full layout (banner + preview), slim two-column landscape
  layout, windowed fallback for tiny heights. The terminal is queried for its
  true cursor grid so Android font scaling cannot push rows past the edge.
- **Clean exit.** Alternate screen, hidden cursor and raw `stty` state are
  restored on quit and on `INT`/`TERM`/`HUP`.

<div align="center">

| <img src="assets/shots/theme-picker.png" alt="Theme picker with 45 themes and palette swatches" width="220"> | <img src="assets/shots/style-picker.png" alt="Style picker with 30 styles" width="220"> | <img src="assets/shots/icon-picker.png" alt="Icon picker with 16 options" width="220"> |
| :---: | :---: | :---: |
| **45 themes** · palette swatches + live preview | **30 styles** · pill, powerline and line | **15 icons + off** · real Nerd Font glyphs |

</div>

---

## The prompt

```text
 󰦝 u0_a199  caution-design 
➜
```

- **Rounded caps are real geometry.** The cap cell carries only the segment color
  as its foreground and no background, so the half-circle glyph itself becomes
  the pill's curved end against the terminal background. Left `U+E0B6` in the
  accent color, right `U+E0B4` in dark.
- **Orange pill** — selectable Nerd Font icon + current user, rendered as
  `<icon> user` inside the accent pill. 15 choices, switched live with
  `caution icon <id|name>` and disabled with `caution icon off`.
- **Yellow pill** — directory + tiny git branch icon (``), merged. One-level
  truncation configurable (`name`, `smart`, `full`). No branch name text, no
  git status counts; the branch icon only appears inside a git repo.
- **Dark pill** — clock and command duration. **Clock is off by default**
  (`caution clock on` shows it); duration appears after commands taking 1.5s+.
- **Chevron ribbon** — at the end of the bar, before the final cap, a ribbon
  steps once through the theme colors (`accent`, `accent2`, `green`, `red`,
  `fg0`) as clean filled chevrons following the pill contour (5 bands by
  default, `caution stripes`).
- `add_newline = false`; the prompt is one line plus the green/red `➜` line.
- **Only two icons exist**: the selected user-pill glyph and the tiny git branch
  glyph. No terminal/folder/lang/clock icons, no decorative gradient bands.

Palette is trimmed to what carries state: accent (user), accent2 (directory +
git), dark (time/duration), green (success arrow), red (error arrow), foreground
(text). Exact colors come from the active theme.

---

## Look controls

Everything is stored in `~/.config/caution/settings.conf` and baked into
`~/.config/caution/active/starship.toml` by `caution apply`.

| Setting | Default | Command | Values |
| --- | --- | --- | --- |
| theme | `gruvbox` | `caution theme <name>` | 45 themes, `caution themes` |
| style | `1` | `caution style <id\|name>` | 30 styles, `caution styles` |
| icon | `shield-lock` | `caution icon <id\|name\|off>` | 15 user-pill icons, `caution icons` |
| clock | `off` | `caution clock [on\|off\|toggle]` | off = time hidden entirely |
| directory | `name` | `caution dir [name\|smart\|full]` | `name` = folder name only, `smart` = `…/name`, `full` = whole path |
| duration | `on` | `caution duration [on\|off\|toggle]` | shows `2s` after slow commands |
| stripes | `5` | `caution stripes [on\|off\|0-12]` | end-of-bar chevron ribbon: one filled chevron step (`U+E0B0`) per band, chained so each band carries a single theme color (`accent`, `accent2`, `green`, `red`, `fg0`) along the pill contour, then one final step back to the pill before the rounded cap |

### Themes (45)

`gruvbox`, `gruvbox-light`, `dracula`, `nord`, `catppuccin-mocha`,
`catppuccin-macchiato`, `catppuccin-frappe`, `catppuccin-latte`,
`tokyo-night`, `tokyo-storm`, `rose-pine`, `rose-pine-moon`,
`solarized-dark`, `solarized-light`, `one-dark`, `monokai`, `everforest`,
`kanagawa`, `ayu-dark`, `ayu-mirage`, `synthwave`, `cyberpunk`, `matrix`,
`ocean`, `forest`, `sunset`, `candy`, `mono`, `amber`, `vapor`,
`harbor-dusk`, `ember-pit`, `crimson-dusk`, `lilac-tide`, `lagoon`,
`malachite`, `lumen-veil`, `forest-glow`, `palenight`, `night-owl`,
`horizon`, `oceanic-next`, `github-dark`, `papercolor-light`, `zenburn`.

Switching theme rewrites the whole bar from the palette block: user pill
(`accent`), directory/git pill (`accent2`), dark pill (`bg1`), pill text
(`fg0`), success/error arrows (`green`, `red`), and every end-of-bar stripe
band. Theme definitions live in `config/themes.conf`:
`id|title|accent|accent2|bg1|fg0|green|red`. Add a line to add a theme.

### Icons (15)

Every icon is a real Nerd Font glyph verified against the bundled
`JetBrainsMonoNerdFontMono-Regular.ttf` and rendered inside the accent user
pill before the username (`<icon> u0_a199`). Switching icons rewrites the
username module only. `caution icon off` removes the glyph.

| id | name | glyph source | codepoint | style |
| --- | --- | --- | --- | --- |
| `hackerrank` | HackerRank | `nf-fa-hackerrank` | `U+EEA5` | hacker / competitive coder |
| `github` | GitHub | `nf-fa-github` | `U+F09B` | software engineer |
| `incognito` | Incognito | `nf-md-incognito` | `U+F05F9` | hat + glasses hacker |
| `shield-lock` | Shield Lock | `nf-md-shield_lock` | `U+F099D` | hardened cyber security (default) |
| `shield-bug` | Shield Bug | `nf-md-shield_bug` | `U+F13DA` | security research / bug bounty |
| `ninja` | Ninja | `nf-fa-user_ninja` | `U+EDCE` | masked ninja hacker |
| `secret-agent` | Secret Agent | `nf-fa-user_secret` | `U+F21B` | spy in fedora + shades |
| `radar` | Radar | `nf-md-radar` | `U+F0437` | recon sweep |
| `fingerprint` | Fingerprint | `nf-md-fingerprint` | `U+F0237` | forensics / identity |
| `shield-key` | Shield Key | `nf-md-shield_key` | `U+F0BC4` | keyed cyber defense |
| `skull-scan` | Skull Scan | `nf-md-skull_scan` | `U+F14C7` | offensive threat scanner |
| `cctv` | CCTV | `nf-md-cctv` | `U+F07AE` | surveillance camera |
| `wireshark` | Wireshark | `nf-custom-wireshark` | `U+E6BA` | packet-analysis fin |
| `bug-check` | Bug Check | `nf-md-bug_check` | `U+F0A2E` | verified bug bounty |
| `code-laptop` | Code Laptop | `nf-fa-laptop_code` | `U+EEA7` | software engineer laptop |

`caution icon` accepts an id, a display name (`"Secret Agent"`), or a Nerd Font
glyph name (`nf-md-radar`). Definitions live in `config/icons.conf`:
`id|name|glyph|nf_name|category`.

### Styles (30)

Three geometries: `pill` (caps + filled backgrounds), `powerline` (filled
segments, no caps, arrow steps), `line` (foreground only, no fill, optional
wrappers).

| # | id | geometry | look |
| --- | --- | --- | --- |
| 1 | classic | pill | rounded caps, chevron pills |
| 2 | round-arrow | pill | rounded caps, `▸` separators |
| 3 | round-pipe | pill | rounded caps, `│` separators |
| 4 | round-angle | pill | rounded caps, `›` separators |
| 5 | round-dot | pill | rounded caps, `·` separators |
| 6 | round-blade | pill | rounded caps, `◆` separators |
| 7 | power-chevron | powerline | solid powerline chevron |
| 8 | power-round | powerline | solid powerline round cap |
| 9 | power-triangle | powerline | `▸` powerline |
| 10 | power-open | powerline | `▹` powerline |
| 11 | power-angle | powerline | `›` powerline |
| 12 | power-pipe | powerline | `│` powerline |
| 13 | power-block | powerline | `█` block steps |
| 14 | square-right | pill | `▐`/`▌` half-block caps |
| 15 | square-bar | pill | thin bar caps |
| 16 | half-left | pill | round left cap, square right cap |
| 17 | half-right | pill | square left cap, round right cap |
| 18 | corner-top | pill | `╭`/`╮` corners |
| 19 | corner-bottom | pill | `╰`/`╯` corners |
| 20 | double-edge | pill | heavy bar caps and separators |
| 21 | line-chevron | line | `▸` separators, no fill |
| 22 | line-pipe | line | `│` separators, no fill |
| 23 | line-angle | line | `›` separators, no fill |
| 24 | line-dot | line | `·` separators, no fill |
| 25 | line-arrow | line | `»` separators, no fill |
| 26 | line-spark | line | `✦` separators, no fill |
| 27 | guillemet | line | `« »` wrapped fields |
| 28 | prim | line | `‹ ›` wrapped fields |
| 29 | line-colon | line | `:` separators, no fill |
| 30 | line-tilde | line | `~` separators, no fill |

Style definitions live in `config/styles.conf`:
`id|name|geom|capL|capR|sep|wrapL|wrapR|note`. The generator in `bin/caution`
builds module formats, main format, and the palette block from the row.

---

## CLI

```bash
caution                # interactive studio in a terminal, home card in pipes
caution studio         # same (aliases: menu, ui)
caution support        # MoMo / BTC / USDT card + opens the repo SUPPORT page
caution apply          # rebuild active config + init cache
caution status         # home, config, active state, theme, style, toggles, cache
caution doctor         # health checks
caution themes         # list 45 themes, mark current
caution theme dracula  # switch theme and apply
caution styles         # list 30 styles, mark current
caution style 14       # switch style by id or name
caution icons          # list 15 user-pill icons + off, mark current
caution icon ninja     # switch user-pill icon by id or name
caution icon off       # disable the user-pill icon
caution clock on       # show the clock; off hides it (default off)
caution duration off   # hide slow-command duration
caution stripes 5      # end-of-bar chevron ribbon bands
caution dir smart      # name | smart | full
caution settings       # print current settings
caution version
```

---

## Support this work

<div align="center">

**Free forever. No paywall, no premium tier, no locked feature.**
Donations buy the hours behind the next build.

[![MTN MoMo](https://img.shields.io/badge/%F0%9F%92%9B_MTN_MoMo-256780344722-FFCC00?style=for-the-badge)](SUPPORT.md)
[![Bitcoin](https://img.shields.io/badge/%E2%82%BF_Bitcoin-BTC-F7931A?style=for-the-badge)](SUPPORT.md)
[![USDT](https://img.shields.io/badge/%E2%B1%AE_USDT-Tron_TRC20-26A17B?style=for-the-badge)](SUPPORT.md)
[![MIT](https://img.shields.io/badge/License-MIT-3DA639?style=for-the-badge)](LICENSE)

</div>

**Active destinations — only these three:**

| Way | Exact destination |
|---|---|
| 📱 MTN Uganda Mobile Money | `256780344722` |
| ₿ Bitcoin | `bc1q7nqhrrj8k0w3ec34u5ghngmxjc634wy3rmxv3h` |
| ₮ USDT on Tron (TRC-20) | `TLVtQLjwZUhV5NiR6EYX451JcWfKpoErYM` |

The old wallets are retired. If any other address shows up, [SUPPORT.md](SUPPORT.md)
is the authority. Full QR cards, step-by-step MoMo dial, network checks and
free ways to help (star, share, open issues, send fixes) live there.

Inside the studio press `m` (or `caution support`) to open the support page
fast. The card prints without a browser with `caution support --print`.

<div align="center">

<img src="assets/shots/support-card.png" alt="caution support card in Termux" width="46%">
&nbsp;
<img src="assets/shots/doctor.png" alt="caution doctor health checks" width="48%">

**`caution support`** — live destinations and repo link.
**`caution doctor`** — every health check on one screen.

</div>

---

## Shell engine

`config/caution.zsh` exports `STARSHIP_CONFIG` and `CAUTION_HOME`, fills
`USER` from `LOGNAME` when Android leaves it empty, shares 100k history,
caches tool init scripts by binary + mtime + size (`zsh/stat`), removes
starship's `RPROMPT` command substitution so the prompt renders once, and
replaces `PROMPT2` with a static continuation marker. History only commits
commands that exit 0: `zshaddhistory` holds each line and a `precmd` hook
adds it with `print -s` only on success, so autosuggestions never replay
failed lines while the prompt status/arrow still sees the real exit code.
Plugins are optional.

---

## Uninstall

```bash
bash uninstall.sh --restore
```

Removes the managed zshrc block, extra-keys line, bundled font (only when the
checksum matches), CLI links, and payload. `--dry-run`, `--force`,
`--keep-payload` are supported. Backups are kept as `*.caution.bak.*`.

---

## Development

```bash
bash tools/lint.sh
bash tools/make-banner.py assets/brand/caution-terminal-src.png config
STARSHIP=/path/to/starship REQUIRE_STARSHIP=1 bash tests/run.sh
```

`tools/make-banner.py` rebuilds the four static banners and 32 sheen frames
from the transparent source PNG using only the Python standard library.
The render suite checks caps, chevron counts, palette bands, two-line output,
the user-pill icon glyph, branch icon with no status counts, and status 127
with the real starship binary. The CLI suite checks config generation, default
icon wiring, cache seeding, `RPROMPT` removal, static continuation, shell
syntax, version, and symlink-resolved home. The features suite renders all 45
themes, 30 styles, 15 icons, clock/duration/dir/stripes toggles, and the new
themes. The studio suite checks the plain fallback, aliases, help, banner
rows, shimmer frames, `caution support --print`, and a guarded pty smoke test
(home, menu, key movement).

**License:** MIT (code) · SIL OFL 1.1 (bundled font).
