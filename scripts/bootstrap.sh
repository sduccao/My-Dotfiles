#!/usr/bin/env bash

set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
source_root="$repo_root/home"
target_root="${HOME}"
backup_root="${HOME}/.dotfiles-backups/$(date +%Y%m%d-%H%M%S)"

DEFAULT_SELECTIONS=(1)
ALL_SELECTIONS=(1 2 3 4 5 6 7 8)
selected_steps=()

usage() {
  cat <<'EOF'
Usage: ./install.sh [--defaults | --all | --steps "1 4 6" | --help]

Steps:
  1  Link dotfiles into $HOME
  2  Install Homebrew
  3  Install packages from Brewfile
  4  Install oh-my-zsh
  5  Install extra zsh plugins
  6  Install nvm
  7  Copy work override examples
  8  Apply macOS keyboard settings
EOF
}

have_step() {
  local wanted="$1"
  local step
  for step in "${selected_steps[@]}"; do
    if [[ "$step" == "$wanted" ]]; then
      return 0
    fi
  done
  return 1
}

parse_step_list() {
  local raw="$1"
  local token

  selected_steps=()
  raw="${raw//,/ }"

  for token in $raw; do
    case "$token" in
      1|2|3|4|5|6|7|8)
        if ! have_step "$token"; then
          selected_steps+=("$token")
        fi
        ;;
      *)
        printf 'Invalid selection: %s\n' "$token" >&2
        exit 1
        ;;
    esac
  done
}

prompt_for_steps() {
  local answer

  printf 'Select setup steps for this machine.\n'
  printf 'Enter space-separated numbers, "a" for all, or press Enter for default (%s).\n' "${DEFAULT_SELECTIONS[*]}"
  printf '\n'
  printf '  1) Link dotfiles into $HOME\n'
  printf '  2) Install Homebrew\n'
  printf '  3) Install packages from Brewfile\n'
  printf '  4) Install oh-my-zsh\n'
  printf '  5) Install extra zsh plugins\n'
  printf '  6) Install nvm\n'
  printf '  7) Copy work override examples\n'
  printf '  8) Apply macOS keyboard settings\n'
  printf '\n'
  read -r -p 'Selection: ' answer

  case "${answer:-}" in
    "")
      selected_steps=("${DEFAULT_SELECTIONS[@]}")
      ;;
    a|A|all|ALL)
      selected_steps=("${ALL_SELECTIONS[@]}")
      ;;
    *)
      parse_step_list "$answer"
      ;;
  esac
}

parse_args() {
  if [[ $# -eq 0 ]]; then
    if [[ -t 0 ]]; then
      prompt_for_steps
    else
      selected_steps=("${DEFAULT_SELECTIONS[@]}")
    fi
    return
  fi

  while [[ $# -gt 0 ]]; do
    case "$1" in
      --defaults)
        selected_steps=("${DEFAULT_SELECTIONS[@]}")
        shift
        ;;
      --all)
        selected_steps=("${ALL_SELECTIONS[@]}")
        shift
        ;;
      --steps)
        if [[ $# -lt 2 ]]; then
          printf '%s requires a value\n' "$1" >&2
          exit 1
        fi
        parse_step_list "$2"
        shift 2
        ;;
      --help|-h)
        usage
        exit 0
        ;;
      *)
        printf 'Unknown argument: %s\n' "$1" >&2
        usage >&2
        exit 1
        ;;
    esac
  done

  if [[ ${#selected_steps[@]} -eq 0 ]]; then
    selected_steps=("${DEFAULT_SELECTIONS[@]}")
  fi
}

is_macos() {
  [[ "$(uname -s)" == "Darwin" ]]
}

load_homebrew_env() {
  if [[ -x /opt/homebrew/bin/brew ]]; then
    eval "$(/opt/homebrew/bin/brew shellenv)"
  elif [[ -x /usr/local/bin/brew ]]; then
    eval "$(/usr/local/bin/brew shellenv)"
  fi
}

install_homebrew() {
  if command -v brew >/dev/null 2>&1; then
    printf 'skip  homebrew already installed\n'
    load_homebrew_env
    return
  fi

  if ! is_macos; then
    printf 'skip  homebrew install is only scripted for macOS\n'
    return
  fi

  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  load_homebrew_env
  printf 'done  homebrew installed\n'
}

install_brew_packages() {
  if ! command -v brew >/dev/null 2>&1; then
    printf 'skip  brew not found; install Homebrew first\n'
    return
  fi

  brew bundle --file="$repo_root/Brewfile"
  printf 'done  Brewfile packages installed\n'
}

install_oh_my_zsh() {
  if [[ -d "$HOME/.oh-my-zsh" ]]; then
    printf 'skip  oh-my-zsh already installed\n'
    return
  fi

  KEEP_ZSHRC=yes RUNZSH=no CHSH=no sh -c \
    "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
  printf 'done  oh-my-zsh installed\n'
}

clone_plugin_if_missing() {
  local plugin_name="$1"
  local plugin_repo="$2"
  local plugin_root="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins"

  mkdir -p "$plugin_root"

  if [[ -d "$plugin_root/$plugin_name" ]]; then
    printf 'skip  %s already installed\n' "$plugin_name"
    return
  fi

  git clone --depth=1 "$plugin_repo" "$plugin_root/$plugin_name"
  printf 'done  %s installed\n' "$plugin_name"
}

install_extra_zsh_plugins() {
  if [[ ! -d "$HOME/.oh-my-zsh" ]]; then
    printf 'skip  oh-my-zsh not found; install it first\n'
    return
  fi

  clone_plugin_if_missing "zsh-autosuggestions" "https://github.com/zsh-users/zsh-autosuggestions"
  clone_plugin_if_missing "zsh-syntax-highlighting" "https://github.com/zsh-users/zsh-syntax-highlighting"
}

install_nvm() {
  if [[ -s "$HOME/.nvm/nvm.sh" ]]; then
    printf 'skip  nvm already installed\n'
    return
  fi

  PROFILE=/dev/null bash -c "$(curl -fsSL https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.4/install.sh)"
  printf 'done  nvm installed\n'
}

apply_macos_defaults() {
  "$repo_root/scripts/apply_macos_defaults.sh"
}

link_file() {
  local source_path="$1"
  local relative_path="${source_path#"$source_root"/}"
  local target_path="${target_root}/${relative_path}"
  local target_dir

  target_dir="$(dirname "$target_path")"
  mkdir -p "$target_dir"

  if [[ -L "$target_path" ]] && [[ "$(readlink "$target_path")" == "$source_path" ]]; then
    printf 'skip  %s\n' "$relative_path"
    return
  fi

  if [[ -e "$target_path" ]] || [[ -L "$target_path" ]]; then
    mkdir -p "$backup_root/$(dirname "$relative_path")"
    mv "$target_path" "$backup_root/$relative_path"
    printf 'backup %s\n' "$relative_path"
  fi

  ln -s "$source_path" "$target_path"
  printf 'link  %s\n' "$relative_path"
}

link_dotfiles() {
  while IFS= read -r source_path; do
    link_file "$source_path"
  done < <(find "$source_root" -type f | sort)
}

copy_example_if_missing() {
  local source_path="$1"
  local target_path="$2"

  if [[ -e "$target_path" ]] || [[ -L "$target_path" ]]; then
    printf 'skip  %s already exists\n' "${target_path#$HOME/}"
    return
  fi

  cp "$source_path" "$target_path"
  printf 'copy  %s\n' "${target_path#$HOME/}"
}

copy_work_examples() {
  copy_example_if_missing "$repo_root/work/.zshrc.work.example" "$HOME/.zshrc.work"
  copy_example_if_missing "$repo_root/work/.gitconfig.work.example" "$HOME/.gitconfig.work"
}

run_selected_steps() {
  if have_step 2; then
    install_homebrew
  fi

  if have_step 3; then
    install_brew_packages
  fi

  if have_step 4; then
    install_oh_my_zsh
  fi

  if have_step 5; then
    install_extra_zsh_plugins
  fi

  if have_step 6; then
    install_nvm
  fi

  if have_step 1; then
    link_dotfiles
  fi

  if have_step 7; then
    copy_work_examples
  fi

  if have_step 8; then
    apply_macos_defaults
  fi
}

printf '\n'
parse_args "$@"
run_selected_steps

printf '\nDone.\n'
printf 'If needed:\n'
printf '  source %s\n' "$HOME/.zshrc"
