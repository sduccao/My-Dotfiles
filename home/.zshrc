# Base entry point for zsh.

export ZSH="${HOME}/.oh-my-zsh"
ZSH_THEME="eastwood"

plugins=(
  git
  colored-man-pages
  command-not-found
  docker
  aws
)

custom_plugin_root="${ZSH_CUSTOM:-$ZSH/custom}/plugins"
if [[ -d "$custom_plugin_root/zsh-autosuggestions" ]]; then
  plugins+=(zsh-autosuggestions)
fi

if [[ -d "$custom_plugin_root/zsh-syntax-highlighting" ]]; then
  plugins+=(zsh-syntax-highlighting)
fi

if [[ -f "$ZSH/oh-my-zsh.sh" ]]; then
  source "$ZSH/oh-my-zsh.sh"
fi

if [[ -f "$HOME/.config/shell/common.sh" ]]; then
  source "$HOME/.config/shell/common.sh"
fi

if [[ -f "$HOME/.zshrc.local" ]]; then
  source "$HOME/.zshrc.local"
fi

if [[ -f "$HOME/.zshrc.work" ]]; then
  source "$HOME/.zshrc.work"
fi
