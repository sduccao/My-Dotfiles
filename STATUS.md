# Status

Last updated: 2026-03-10

## Current state

This repo now contains:

- a `home/`-based dotfiles layout
- an interactive installer in `install.sh` and `scripts/bootstrap.sh`
- optional macOS bootstrap steps for:
  - Homebrew
  - Brewfile packages
  - `oh-my-zsh`
  - extra zsh plugins
  - `nvm`
  - work override file copies
  - macOS keyboard repeat settings
- a portable shell setup using:
  - `oh-my-zsh`
  - the `git` plugin
  - shared shell logic in `home/.config/shell/common.sh`
- a saved Karabiner reference config in `karabiner/karabiner.json`

## Decisions made

- Use `oh-my-zsh` Git plugin behavior instead of custom Git aliases.
- Keep shared shell logic in `home/.config/shell/common.sh`.
- Keep work-specific config in local override files such as `~/.zshrc.work` and `~/.gitconfig.work`.
- Keep Karabiner config as a saved JSON reference only, not an automatically applied step.
- Keep AWS-specific settings out of the scaffold.

## macOS values captured

- `InitialKeyRepeat = 10`
- `KeyRepeat = 1`

These are available as optional install step `8`.

## Files worth starting with next time

- `home/.zshrc`
- `home/.config/shell/common.sh`
- `home/.zprofile`
- `home/.gitconfig`
- `README.md`

## Useful commands

Show installer menu:

```sh
./install.sh
```

Show installer help:

```sh
./install.sh --help
```

Apply only keyboard settings:

```sh
./install.sh --steps "8"
```

## Not done yet

- fill in real personal values in `home/.gitconfig`
- decide whether to keep the current plugin list exactly as-is
- optionally add Linux support
- optionally add more real shell aliases, PATH entries, or editor config
- optionally commit the repo state

## Notes

- The installer logic has been syntax-checked.
- The menu flow was tested against a temporary `HOME`.
- Real install steps were not run against your actual machine during this session.
