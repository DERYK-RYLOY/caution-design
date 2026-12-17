# Contributing

Thanks for helping make the caution prompt better.

## What is welcome

- **Theme fixes.** If a palette in `config/themes.conf` is hard to read on a dark
  or light terminal, say which theme, which segment, and what it looks like.
- **New themes and styles.** Add a row to `config/themes.conf` or
  `config/styles.conf`, then run the suite so we know it renders.
- **Icon additions.** Real Nerd Font glyphs that exist in the bundled
  `JetBrainsMonoNerdFontMono-Regular.ttf` only, with the codepoint listed.
- **Studio and CLI improvements.** Layout bugs, key handling, faster rendering,
  clearer error messages.
- **Docs corrections.** Every banner row count, screenshot, and command in the
  README should match what ships.

## What is not welcome

- Removing free features or putting anything behind a payment.
- Breaking the existing defaults: 45 themes, 30 styles, 15 icons, clock off,
  duration on, 5 stripes, `gruvbox`, `classic`, `shield-lock`, `name` dir.
- Shipping banner art with a background plate. The wordmark floats.
- Unverified glyphs that render as tofu on Termux.

## How to propose a change

1. Open an issue describing the change.
2. Fork the repository and create a branch.
3. Edit the relevant file in `bin/`, `config/`, `tools/`, or `tests/`.
4. Run `bash tools/lint.sh` and `bash tests/run.sh` on the phone.
5. Open a pull request explaining what changed and why.

## Style rules

- Short sentences, plain words.
- Shell stays POSIX-friendly bash 4+, no GNU-only flags on the phone path.
- Rebuild banners with `python tools/make-banner.py assets/brand/caution-terminal-src.png config`.
- Keep new tables and keys mirrored in `bin/caution` help and `README.md`.
- Screenshots are real Termux captures, cropped to the content region.

## License note

By contributing you agree that your contribution is licensed under the MIT License in this repository.
