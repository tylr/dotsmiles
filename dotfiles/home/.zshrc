# Enable Powerlevel10k instant prompt. Should stay close to the top of ~/dotfiles/.zshrc.
# Initialization code that may require console input (password prompts, [y/n]
# confirmations, etc.) must go above this block; everything else may go below.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# Use the mounted config dir if provided
export ZDOTDIR="${ZDOTDIR:-$HOME}"

# Point to Oh My Zsh installed in the image
export ZSH="${ZSH:-$HOME/.oh-my-zsh}"
export ZSH_CUSTOM="${ZSH_CUSTOM:-$ZSH/custom}"

# Theme + plugins
ZSH_THEME="powerlevel10k/powerlevel10k"
plugins=(git zsh-autosuggestions zsh-syntax-highlighting)

# Load OMZ
source "$ZSH/oh-my-zsh.sh"

# Load Powerlevel10k config if present (in your mounted config dir)
[[ -f "$ZDOTDIR/.p10k.zsh" ]] && source "$ZDOTDIR/.p10k.zsh"

# macOS-friendly keybindings for word navigation/editing in terminals
# macOS-friendly keybindings for word navigation/editing in terminals
# iTerm/Terminal send ESC (Meta) + key sequences for Option modifiers.
if [[ -t 1 ]]; then
  autoload -Uz zle
  bindkey "^[^[[D" backward-word        # Option + Left (ESC ESC [ D)
  bindkey "^[^[[C" forward-word         # Option + Right
  bindkey "^[b" backward-word           # ESC b (fallback)
  bindkey "^[f" forward-word            # ESC f
  bindkey "^[^H" backward-kill-word     # Option + Backspace
  bindkey "^[^?" backward-kill-word     # Option + Delete
  bindkey "^[d" kill-word               # Option + Delete (fn forward delete)
fi
