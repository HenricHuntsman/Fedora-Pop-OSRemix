# ~/.bashrc — Fedora-Pop
# If not running interactively, don't do anything
case $- in
    *i*) ;;
      *) return;;
esac

# Standard Fedora prompt with a Pop-ish accent
PS1='[\u@fedorapop \W]\$ '

export EDITOR=vim
export VISUAL=vim
export HISTSIZE=10000
export HISTFILESIZE=20000
export HISTCONTROL=ignoreboth

# Aliases
alias ll='ls -alF'
alias la='ls -A'
alias l='ls -CF'
alias ..='cd ..'
alias grep='grep --color=auto'

# Starship if present
[ -x /usr/bin/starship ] && eval "$(starship init bash)"

# Fastfetch on login
[ -x /usr/bin/fastfetch ] && fastfetch --logo small 2>/dev/null || true