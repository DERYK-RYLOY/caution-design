# caution design

A starship prompt for Termux that reproduces the Space Bums reference look
exactly: orange user pill → yellow directory pill → blue/aqua ribbon → dark
time pill, with a green two-line arrow. Built for a 59-column phone screen.

**Version:** 1.0.0 · **License:** MIT (code), SIL OFL 1.1 (bundled font)

## The design

```
[ user ] ▶ [ dir ] ▶ [ git ] ▶ [ blue ][ aqua ] ▶ [ time ] ▶
➜
```

- rounded ends are real geometry: the cap cell carries only the segment color
  as its foreground and no background, so the half-circle glyph itself becomes
  the rectangle's curved end against the terminal background — nothing pasted
  onto a square block. left U+E0B6 in orange, right U+E0B4 in dark
- orange user pill (`u0_a199` on Termux), terminal glyph
- yellow directory pill with folder glyph, one-level truncation (`…/`)
- optional git band (aqua) and language band (blue), hidden when empty
- fixed blue → aqua gradient ribbon, then dark time pill with clock glyph
- dark right cap U+E0B4, chevrons U+E0B0
- `add_newline = false`; prompt is one line plus the arrow line

Palette is the exact starship `gruvbox-rainbow` set: orange `#d65d0e`,
yellow `#d79921`, blue `#458588`, aqua `#689d6a`, dark `#3c3836`,
foreground `#fbf1c7`.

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
replaces `PROMPT2` with a static continuation marker. Plugins are optional.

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
