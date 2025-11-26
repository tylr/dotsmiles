# General aliases
alias ll='ls -alF'
alias la='ls -A'
alias l='ls -CF'
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'
alias ~='cd ~'
alias -- -='cd -'

# Directory stack navigation (pushd/popd)
alias d='dirs -v'              # Show directory stack with numbers
alias 1='cd -'                 # Go to previous directory
alias 2='cd -2'                # Go to directory #2 in stack
alias 3='cd -3'                # Go to directory #3 in stack
alias 4='cd -4'                # Go to directory #4 in stack
alias 5='cd -5'                # Go to directory #5 in stack
alias 6='cd -6'                # Go to directory #6 in stack
alias 7='cd -7'                # Go to directory #7 in stack
alias 8='cd -8'                # Go to directory #8 in stack
alias 9='cd -9'                # Go to directory #9 in stack
alias pd='pushd'               # Push directory onto stack
alias po='popd'                # Pop directory from stack

# Git aliases
alias g='git'
alias ga='git add'
alias gaa='git add --all'
alias gap='git add --patch'
alias gb='git branch'
alias gba='git branch --all'
alias gbd='git branch --delete'
alias gc='git commit --verbose'
alias gca='git commit --all --verbose'
alias gcm='git commit --message'
alias gco='git checkout'
alias gd='git diff'
alias gds='git diff --staged'
alias gf='git fetch'
alias gl='git pull'
alias gp='git push'
alias gs='git status'
alias gst='git stash'
alias gstp='git stash pop'
alias gsw='git switch'
alias glog='git log --oneline --decorate --graph'
alias gloga='git log --oneline --decorate --graph --all'

# Docker aliases
alias d='docker'
alias dc='docker-compose'
alias dcu='docker-compose up'
alias dcd='docker-compose down'
alias dcb='docker-compose build'
alias dce='docker-compose exec'
alias dps='docker ps'
alias dpsa='docker ps -a'
alias dimg='docker images'
alias dexec='docker exec -it'

# Development aliases
alias dev='cd ~/Development/dev'
alias projects='cd ~/Development/dev/projects'

# Editor aliases
alias vim='nvim'
alias vi='nvim'
alias e='nvim'

# System aliases
alias c='clear'
alias h='history'
alias path='echo $PATH | tr ":" "\n"'
alias reload='source ~/.zshrc'
alias zshconfig='nvim ~/.zshrc'
alias ohmyzsh='nvim ~/.oh-my-zsh'

# macOS specific aliases
if [[ "$OSTYPE" == "darwin"* ]]; then
  alias ls='ls -G'
  alias ll='ls -alFG'
  alias la='ls -AG'
  alias l='ls -CFG'
  alias updatedb='sudo /usr/libexec/locate.updatedb'
fi

# Utility aliases
alias grep='grep --color=auto'
alias fgrep='fgrep --color=auto'
alias egrep='egrep --color=auto'
alias df='df -h'
alias du='du -h'
alias free='free -h'
alias ps='ps aux'
alias psgrep='ps aux | grep -v grep | grep -i -e VSZ -e'

# Network aliases
alias ping='ping -c 5'
alias ports='netstat -tulanp'
alias myip='curl -s https://api.ipify.org'

# File operations
alias cp='cp -i'
alias mv='mv -i'
alias rm='rm -i'
alias mkdir='mkdir -pv'

# Aliases for convenience
alias vi='nvim'
