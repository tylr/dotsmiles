# Path to your Oh My Zsh installation.
export ZSH="$HOME/.oh-my-zsh"

# Set name of the theme to load
# See https://github.com/ohmyzsh/ohmyzsh/wiki/Themes
ZSH_THEME="powerlevel10k/powerlevel10k"

# Suppress instant prompt warnings in containers (we show welcome messages)
if [ -n "${PROJECT:-}" ]; then
  typeset -g POWERLEVEL9K_INSTANT_PROMPT=quiet
fi

# Enable Powerlevel10k instant prompt. Should stay close to the top of ~/.zshrc.
# Initialization code that may require console input (password prompts, [y/n]
# confirmations, etc.) must go above this block; everything else may go below.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# Uncomment the following line to use case-sensitive completion.
# CASE_SENSITIVE="true"

# Uncomment the following line to use hyphen-insensitive completion.
# Case-sensitive completion must be off. _ and - will be interchangeable.
# HYPHEN_INSENSITIVE="true"

# Uncomment one of the following lines to change the auto-update behavior
zstyle ':omz:update' mode auto      # update automatically without asking
zstyle ':omz:update' frequency 13  # update every 13 days

# Uncomment the following line if pasting URLs and other text is messed up.
# DISABLE_MAGIC_FUNCTIONS="true"

# Uncomment the following line to disable colors in ls.
# DISABLE_LS_COLORS="true"

# Uncomment the following line to disable auto-setting terminal title.
# DISABLE_AUTO_TITLE="true"

# Uncomment the following line to enable command auto-correction.
# ENABLE_CORRECTION="true"

# Uncomment the following line to display red dots whilst waiting for completion.
# You can also set it to another string to have that shown instead of the default red dots.
# e.g. COMPLETION_WAITING_DOTS="%F{yellow}waiting...%f"
# Caution: this setting can cause issues with multiline prompts in zsh < 5.7.1 (see #5765)
# COMPLETION_WAITING_DOTS="true"

# Uncomment the following line if you want to disable marking untracked files
# under VCS as dirty. This makes repository status check for large repositories
# much, much faster.
# DISABLE_UNTRACKED_FILES_DIRTY="true"

# Uncomment the following line if you want to change the command execution time
# stamp shown in the history command output.
# You can set one of the optional three formats:
# "mm/dd/yyyy"|"dd.mm.yyyy"|"yyyy-mm-dd"
# or set a custom format using the strftime function format specifications,
# see 'man strftime' for details.
HIST_STAMPS="yyyy-mm-dd"

# Which plugins would you like to load?
# Standard plugins can be found in $ZSH/plugins/
# Custom plugins may be added to $ZSH_CUSTOM/plugins/
# Example format: plugins=(rails git textmate ruby lighthouse)
# Add wisely, as too many plugins slow down shell startup.
plugins=(
  git
  zsh-autosuggestions
  zsh-syntax-highlighting
  colored-man-pages
  command-not-found
  docker
  docker-compose
  extract
  history-substring-search
  sudo
  web-search
)

source $ZSH/oh-my-zsh.sh

# User configuration

# Export PATH
export PATH="$HOME/.local/bin:$PATH"

# Set language environment
export LANG=en_US.UTF-8
export LC_ALL=en_US.UTF-8

# Preferred editor for local and remote sessions
if [[ -n $SSH_CONNECTION ]]; then
  export EDITOR='vim'
else
  export EDITOR='nvim'
fi

# History configuration - INFINITE HISTORY
HISTFILE=~/.zsh_history
HISTSIZE=999999999             # Essentially infinite history size
SAVEHIST=999999999             # Save essentially infinite history entries
setopt SHARE_HISTORY           # Share history between all sessions
setopt HIST_EXPIRE_DUPS_FIRST # Expire duplicate entries first when trimming history
setopt HIST_IGNORE_DUPS       # Don't record an entry that was just recorded again
setopt HIST_IGNORE_ALL_DUPS   # Delete old recorded entry if new entry is a duplicate
setopt HIST_FIND_NO_DUPS      # Do not display a line previously found
setopt HIST_IGNORE_SPACE      # Don't record an entry starting with a space
setopt HIST_SAVE_NO_DUPS      # Don't write duplicate entries in the history file
setopt HIST_REDUCE_BLANKS     # Remove superfluous blanks before recording entry
setopt HIST_VERIFY            # Show command with history expansion before running it
setopt APPEND_HISTORY         # Append to history file, don't overwrite
setopt INC_APPEND_HISTORY     # Write to history file immediately, not on exit

# Directory navigation - Enhanced pushd/popd and auto-cd
setopt AUTO_CD                 # cd by typing directory name if it's not a command
setopt AUTO_PUSHD              # Make cd push the old directory onto the directory stack
setopt PUSHD_IGNORE_DUPS       # Don't push multiple copies of the same directory onto the stack
setopt PUSHD_SILENT            # Do not print the directory stack after pushd or popd
setopt PUSHD_MINUS             # Exchange the meanings of '+' and '-' when used with a number
setopt PUSHD_TO_HOME           # pushd with no arguments acts like `pushd $HOME`
setopt CDABLE_VARS             # If argument to cd is not a directory, try to expand it as a variable
setopt AUTO_NAME_DIRS          # Automatically add named directories for each directory you cd into

# Completion
setopt COMPLETE_IN_WORD        # Complete from both ends of a word
setopt ALWAYS_TO_END           # Move cursor to the end of a completed word

# Other useful options
setopt CORRECT                 # Try to correct the spelling of commands
setopt EXTENDED_GLOB           # Use extended globbing syntax

# Load custom dotfiles
if [ -d "$HOME/.config/zsh" ]; then
  for file in "$HOME/.config/zsh"/*.zsh; do
    [ -r "$file" ] && [ -f "$file" ] && source "$file"
  done
  unset file
fi

# To customize prompt, run `p10k configure` or edit ~/.p10k.zsh.
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh

# Container-friendly PATH adjustments
export PATH="$HOME/.local/bin:/usr/local/bin:$PATH"

# Google Cloud SDK PATH
export PATH="$PATH:/usr/lib/google-cloud-sdk/bin"

# Display welcome message in container
if [ -n "${PROJECT:-}" ]; then
  echo ""
  echo "🚀 Development Environment for: ${PROJECT}"
  echo "📂 Workspace: /workspace"
  echo "🔧 Tools: nvim, git, aws-cli, gcloud, node, python3"
  echo ""
fi
