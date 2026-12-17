# caution design

A starship prompt for Termux with real rounded ribbon caps, no icons, and
only colors that signal state. Built for a 59-column phone screen.

**Version:** 1.0.0 · **License:** MIT (code), SIL OFL 1.1 (bundled font)

## The design

```
orange pill [ user ] ▶ yellow pill [ dir git ] ▶ dark pill [ 13:31 ]
➜
```

- rounded ends are real geometry: the cap cell carries only the segment color
  as its foreground and no background, so the half-circle glyph itself becomes
  the rectangle's curved end against the terminal background — nothing pasted
  onto a square block. left U+E0B6 in orange, right U+E0B4 in dark
- orange pill = current user (`u0_a199` on Termux); no icon glyph
- yellow pill = directory + git branch/status, merged; hidden when not in a
  repo; one-level truncation (`…/`)
- dark pill = clock (`%H:%M`), and command duration when a command takes
  1.5s or longer (so the duration only appears when there is one to show)
- `add_newline = false`; prompt is one line plus the green/red `➜` line
- no decorative gradient bands, no terminal/folder/git/lang/clock icons

Palette is trimmed to what carries state: orange `#d65d0e`, yellow `#d79921`,
dark `#3c3836`, green `#98971a`, red `#cc241d`, foreground `#fbf1c7`.

## Install on Termux

```bash
bash install.sh
```

The installer checks the Termux prefix, installs packages, stages the bundled
Nerd Font, deploys `config/bin/tools`, links `caution` into `$PREFIX/bin`,
seeds the active config and init cache, clones pinned zsh plugins, wires the
managed block in `~/.zshrc`, adds the two-row extra-keys line, and sets zsh as
the login shell. Flags: `--skip-update --no-font --no-plugins --dry-run
--force -h`.

Open a new session. No atuin startup cost; starship/zoxide/fzf init scripts
are cached and re-sourced from `$HOME/.config/caution/cache`.

## CLI

```bash
caution apply     # rebuild active config + init cache
caution status    # home, config, active state, cache count
caution doctor    # health checks
caution version
```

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
git branch, and status 127 with the real starship binary. The CLI suite
checks config generation, cache seeding, `RPROMPT` removal, static
continuation, shell syntax, and version.
