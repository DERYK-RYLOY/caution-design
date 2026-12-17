# caution design

A starship prompt for Termux with real rounded ribbon caps, a selectable Nerd
Font user-pill icon, and a configurable look: 30 prompt styles, 45 color
themes, 15 user-pill icons, clock off by default, and a one-shot installer.
Built for a 59-column phone screen.

**Version:** 1.0.0 · **License:** MIT (code), SIL OFL 1.1 (bundled font)

## The design

```
 󰦝 u0_a199  caution-design 
➜
```

- rounded ends are real geometry: the cap cell carries only the segment color
  as its foreground and no background, so the half-circle glyph itself becomes
  the rectangle's curved end against the terminal background. left U+E0B6 in
  the accent color, right U+E0B4 in dark
- orange pill = selectable Nerd Font icon + current user (`u0_a199` on
  Termux), rendered as `<icon> user` inside the accent pill; 15 choices,
  switched live with `caution icon <id|name>` and disabled with `caution icon off`
- yellow pill = directory + tiny git branch icon (``), merged; one-level
  truncation configurable (`name`, `smart`, `full`). No branch name text, no
  git status counts (modified/untracked/ahead/behind/staged) — the icon
  appears only inside a git repo
- dark pill = clock and command duration; **clock is off by default** and
  toggled with `caution clock on`; duration appears when a command takes
  1.5s or longer; at the very end of the bar, right before the final curve,
  a chevron ribbon steps once through the theme colors (`accent`, `accent2`,
  `green`, `red`, `fg0`) as clean filled chevrons following the pill contour,
  then returns to the pill before the rounded cap (5 bands by default,
  `caution stripes`)
- `add_newline = false`; prompt is one line plus the green/red `➜` line
- only two icons exist: the selected user-pill glyph and the tiny git branch
  glyph; no terminal/folder/lang/clock icons, no decorative gradient bands

Palette is trimmed to what carries state: accent (user), accent2 (directory +
git), dark (time/duration), green (success arrow), red (error arrow),
foreground (text). The exact colors come from the active theme.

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
| stripes | `5` | `caution stripes [on\|off\|0-12]` | end-of-bar chevron ribbon: one filled chevron step (U+E0B0) per band, chained so each band carries a single theme color (`accent`, `accent2`, `green`, `red`, `fg0`) along the pill contour, then one final step back to the pill before the rounded cap |

### Themes (45)

`gruvbox`, `gruvbox-light`, `dracula`, `nord`, `catppuccin-mocha`,
`catppuccin-macchiato`, `catppuccin-frappe`, `catppuccin-latte`,
`tokyo-night`, `tokyo-storm`, `rose-pine`, `rose-pine-moon`,
`solarized-dark`, `solarized-light`, `one-dark`, `monokai`, `everforest`,
`kanagawa`, `ayu-dark`, `ayu-mirage`, `synthwave`, `cyberpunk`, `matrix`,
`ocean`, `forest`, `sunset`, `candy`, `mono`, `amber`, `vapor`.

Fifteen more come from colour studies of reference palettes (sunset harbor,
ember pit, crimson dusk, lilac tide, lagoon, malachite, lumen veil, forest
glow) and seven well-known editor palettes:

`harbor-dusk`, `ember-pit`, `crimson-dusk`, `lilac-tide`, `lagoon`,
`malachite`, `lumen-veil`, `forest-glow`, `palenight`, `night-owl`,
`horizon`, `oceanic-next`, `github-dark`, `papercolor-light`, `zenburn`.

Switching theme rewrites the whole bar from the palette block: user pill
(`accent`), directory/git pill (`accent2`), dark pill (`bg1`), pill text
(`fg0`), success/error arrows (`green`, `red`), and every end-of-bar stripe
band (`accent`, `accent2`, `green`, `red`, `fg0`). Pill accents and stripe
bands are tuned per theme for legible pill text and distinct adjacent bands.

Theme definitions live in `config/themes.conf`: `id|title|accent|accent2|bg1|fg0|green|red`.
Add a line to add a theme; it shows up in `caution themes` immediately.

### Icons (15)

Every icon is a real Nerd Font glyph verified against the bundled
`JetBrainsMonoNerdFontMono-Regular.ttf` and rendered inside the accent user
pill before the username (`<icon> u0_a199`). Switching icons rewrites the
username module only — theme, style, directory, and toggles stay untouched.
`caution icon off` removes the glyph and keeps the plain `u0_a199` pill.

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

`caution icon` accepts an id, a display name (`"Secret Agent"`), or a Nerd
Font glyph name (`nf-md-radar`); `caution icon off` disables it. Icon
definitions live in `config/icons.conf`: `id|name|glyph|nf_name|category`.
Add a row to add another icon; it shows up in `caution icons` immediately.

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
`id|name|geom|capL|capR|sep|wrapL|wrapR|note`. The generator in
`bin/caution` builds module formats, main format, and the palette block from
the row, so the table is the single source of truth.

## One-shot install

On Termux, run the self-contained installer (payload embedded, installs
packages and sets up everything):

```bash
bash caution-install.sh
```

Build it from a checkout with:

```bash
bash tools/build-dist.sh    # writes dist/caution-install.sh
```

Or run the repo installer directly:

```bash
bash install.sh
```

If `install.sh` is piped without a checkout beside it, it downloads the
repo from `CAUTION_URL` (git URL or `.tar.gz`) and continues.

The installer checks the Termux prefix, installs packages, stages the
bundled Nerd Font, deploys `config/bin/tools`, links `caution` into
`$PREFIX/bin`, generates the active config and seeds the init cache, clones
pinned zsh plugins, wires the managed block in `~/.zshrc`, adds the two-row
extra-keys line, and sets zsh as the login shell. It keeps existing
`settings.conf` across upgrades. Flags: `--skip-update --no-font
--no-plugins --dry-run --force -h`.

Open a new session. No atuin startup cost; starship/zoxide/fzf init scripts
are cached and re-sourced from `$HOME/.config/caution/cache`.

## CLI

```bash
caution                # interactive studio in a terminal, home card in pipes
caution studio         # same (aliases: menu, ui)
caution apply          # rebuild active config + init cache
caution status         # home, config, active state, theme, style, toggles, cache count
caution doctor         # health checks
caution themes         # list 45 themes, mark current
caution theme dracula  # switch theme
caution styles         # list 30 styles, mark current
caution style 14       # switch style by id or name
caution icons          # list 15 user-pill icons + off, mark current
caution icon ninja     # switch user-pill icon by id or name
caution icon off       # disable the user-pill icon
caution clock on       # show the clock; off hides it (default off)
caution duration off   # hide slow-command duration
caution stripes 5      # end-of-bar chevron ribbon stepping through theme colors, one per band
caution dir smart      # name | smart | full
caution settings       # print current settings
caution version
```

## Interactive studio

Bare `caution` opens a full-screen studio when stdin and stdout are a
terminal; in scripts or pipes it prints the same state as a plain home card.

- Top banner: truecolor half-block rendering of the wordmark, picked from
  four sizes (34/46/56/64 columns) to match the terminal width.
- Menu: `LOOK` (theme, style, icon), `BAR` (clock, duration, dir, stripes),
  `SYSTEM` (preview, apply, doctor, quit). `↑↓` / `j k` move, `←→` / `h l`
  change the value in place and apply it immediately, `Enter` opens or runs
  the row, `t s i c u d r p a x q` jump straight to a row, `q` quits.
- Theme, style and icon pickers scroll the full list, show a live
  `starship prompt` preview plus palette swatches for themes, and apply the
  highlighted entry with `Enter` while staying open; `Esc` goes back.
- Layouts adapt: full layout with banner and preview, a two-column slim
  layout for short landscape screens, and a windowed menu for tiny heights.
  The terminal is queried for its real cursor grid so Android font scaling
  cannot push rows past the right edge.
- The studio only calls the same subcommands listed below, so it can never
  drift from the scriptable CLI. Alternate screen, hidden cursor and raw
  `stty` state are restored on exit and on signals.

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

## Uninstall

```bash
bash uninstall.sh --restore
```

Removes the managed zshrc block, extra-keys line, bundled font (only when the
checksum matches), CLI links, and payload. `--dry-run`, `--force`,
`--keep-payload` are supported. Backups are kept as `*.caution.bak.*`.

## Development

```bash
bash tools/lint.sh
STARSHIP=/path/to/starship REQUIRE_STARSHIP=1 bash tests/run.sh
```

The render suite checks cap/chevron counts, palette bands, two-line output,
the user-pill icon glyph, git branch icon with no branch-name text or status
counts even in a dirty repo, and status 127 with the real starship binary. The CLI suite
checks config generation, default icon wiring, cache seeding, `RPROMPT` removal, static
continuation, shell syntax, version, and symlink-resolved home. The features
suite checks all 45 themes, all 30 styles rendering clean, all 15 icons
applying with the glyph placed before the username in the pill, icon
on/off/name/nf-name lookup, icon and theme switches preserving each other,
clock off by default and on when toggled, directory modes, duration toggle,
and the end-of-bar theme-colored stripes (band count, colors, on/off). It
also switches through the 15 new themes and checks that every palette role
is rewritten and the live rendered prompt changes accent, pill, and stripe
colors, then restores gruvbox unchanged.
