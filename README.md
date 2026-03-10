# my_dotfiles

Dotfiles scaffold for a new work machine.

## Structure

- `home/`: files that map directly into `$HOME`
- `work/`: example work-only overrides that should be copied locally and kept out of git
- `scripts/`: bootstrap helpers
- `install.sh`: entry point for linking files into `$HOME`
- `home/.zshrc`: bootstraps `oh-my-zsh` with your shell plugin setup
- `Brewfile`: optional Homebrew packages for a new Mac
- `karabiner/`: saved Karabiner JSON configs for later manual reuse

## Layout

```text
home/
  .zprofile
  .zshrc
  .gitconfig
  .config/
    shell/
      common.sh
    nvim/
      init.lua
    tmux/
      tmux.conf
work/
  .gitconfig.work.example
  .zshrc.work.example
karabiner/
  karabiner.json
scripts/
  apply_macos_defaults.sh
  bootstrap.sh
install.sh
```

## Usage

Run the installer:

```sh
./install.sh
```

You can also skip the menu:

```sh
./install.sh --defaults
./install.sh --all
./install.sh --steps "2 3 4 6 1 8"
```

This will:

1. Show a small selection UI so you can choose what to install on that machine
2. Create symlinks from `home/` into your home directory when you select dotfile linking
3. Back up any existing conflicting files into `~/.dotfiles-backups/<timestamp>/`
4. Leave `.local` and work-only files under your control

Saved files under `karabiner/` are reference configs only. They are not linked or applied by the installer.

## Shell setup

The zsh scaffold assumes `oh-my-zsh` is installed at `~/.oh-my-zsh` and uses the same Git workflow you currently use through the `git` plugin.

Included plugins:

- `git`
- `colored-man-pages`
- `command-not-found`
- `docker`
- `aws`

Common shell config in `home/.config/shell/common.sh` avoids redefining Git aliases so `oh-my-zsh` stays the source of truth for commands like `gcb`, `gst`, `ggp`, and `ggf`.

The shared shell config also loads `nvm` using your current layout at `~/.nvm`.

Optional install steps can also set up:

- Homebrew
- packages from `Brewfile`
- `oh-my-zsh`
- `zsh-autosuggestions`
- `zsh-syntax-highlighting`
- `nvm`
- macOS keyboard repeat settings

The optional macOS defaults step currently sets:

- `InitialKeyRepeat=10`
- `KeyRepeat=1`

## Recommended workflow

1. Keep shared defaults in `home/`
2. Keep shared shell aliases, history, and tool init in `home/.config/shell/common.sh`
3. Copy `work/.zshrc.work.example` to `~/.zshrc.work` and add company-specific shell setup
4. Copy `work/.gitconfig.work.example` to `~/.gitconfig.work` and add work identity or signing config
5. Put secrets in untracked local files such as `~/.zshrc.local`

AWS-specific exports and profiles are intentionally not included in this scaffold.

## Next steps

- Fill in aliases and PATH changes in `home/.config/shell/common.sh`
- Add your preferred Neovim config under `home/.config/nvim/`
- Extend `install.sh` if you want package installation for macOS or Linux
