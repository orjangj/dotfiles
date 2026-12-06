# vim:ft=bash

# General

# Only alias in interactive shells and only if eza exists
if [[ $- == *i* ]] && command -v eza >/dev/null; then
  alias ls='eza --group-directories-first --icons=auto'
  alias ll='eza -l -h --git --group-directories-first --icons=auto --time-style=long-iso'
  alias la='ll -a'
  alias lt='eza -T -L 2 --git-ignore --icons=auto'    # tree, 2 levels, skips gitignored files
  alias lm='ll -s modified -r'                        # newest first
else
  alias ls='ls --color=auto --group-directories-first'
  alias ll='ls -lh'
  alias la='ll -A'
  alias lm='ll -t'
  alias l='ls -CF'
fi

alias grep='grep --color=auto'
alias fgrep='fgrep --color=auto'
alias egrep='egrep --color=auto'
alias cp='cp -v'
alias mv='mv -v'
alias rm='rm -I'
alias mkdir='mkdir -pv'
alias rmdir='rmdir -v'
alias v='nvim'
alias docs='cd ~/Documents'
alias dls='cd ~/Downloads'
alias wallpapers='cd ~/.local/share/backgrounds/wallpapers'
alias repos='cd ~/projects/git'

# Workarounds for older machines where terminfo or termcap for xterm-kitty or
# xterm-alacritty are not available
ssh() { TERM=xterm-256color command ssh "$@"; }

if type pyserial-miniterm &> /dev/null; then
  alias miniterm='pyserial-miniterm'
fi

if type bat &> /dev/null; then
  alias cat='bat --plain'
fi

# Nice to have aliases
alias open=xdg-open
alias resource='. ~/.bash_profile'
alias reload='exec $SHELL -l'

# This need some more customization (not sure what I want yet)
#alias du="du -S | sort -n -r | less -F"
alias dsize='du -ah --max-depth=1 --apparent-size | sort -h'
alias df='df -h'

dusage() {
  if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    # Inside a git repo: exclude whatever .gitignore ignores, plus .git itself
    du -Sh --exclude=.git -X <(git ls-files -oi --exclude-standard --directory | sed 's:/$::') "$@"
  else
    du -Sh "$@"
  fi | sort -hr | less -F
}

# Navigation aliases
# -----------------------------------------------------------------------------

alias cdl='cd -'
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'
alias .....='cd ../../../..'
alias .4='cd ../../../..'
alias .5='cd ../../../../..'

# Time
# -----------------------------------------------------------------------------

alias now='date +"%Y-%m-%dT%H:%M:%S"'
alias unow='date -u +"%Y-%m-%dT%H:%M:%S"'
alias nowdate='date +"%Y-%m-%d"'
alias unowdate='date -u +"%Y-%m-%d"'
alias nowtime='date +"%T"'
alias unowtime='date -u +"%T"'
alias timestamp='date -u +%s'
alias week='date +"%Y-W%V"'
alias weekday='date +"%u"'

# Networking
# -----------------------------------------------------------------------------

alias ping='ping -c 5'
alias fastping='ping -c 20 -i.2'

alias ips="ifconfig -a | grep -o 'inet6\? \(addr:\)\?\s\?\(\(\([0-9]\+\.\)\{3\}[0-9]\+\)\|[a-fA-F0-9:]\+\)' | awk '{ sub(/inet6? (addr:)? ?/, \"\"); print }'"
alias localip="ip route get 1 | sed 's/^.*src \([^ ]*\).*$/\1/;q'"
alias publicip='curl https://ipinfo.io/ip'

# Sysadmin
# -----------------------------------------------------------------------------

mnt() { mount | awk -F' ' '{ printf "%s\t%s\n",$1,$3; }' | column -t | grep -E ^/dev/ | sort; }
alias path='echo -e ${PATH//:/\\n}'

# Git
# -----------------------------------------------------------------------------

alias gst='git status'
alias gd='git diff'
alias gcb='git checkout -b'
alias gp='git push'
alias gsta='git stash push'
alias gstaa='git stash apply'
alias gstc='git stash clear'
alias gstl='git stash list'
alias gstp='git stash pop'
alias gsu='git submodule update'
alias gsuir='git submodule update --init --recursive'

# Other
# -----------------------------------------------------------------------------

if type colordiff &> /dev/null; then
  alias diff='colordiff'
fi
if type dir &> /dev/null; then
  alias dir='dir --color=auto'
fi
if type vdir &> /dev/null; then
  alias vdir='vdir --color=auto'
fi
