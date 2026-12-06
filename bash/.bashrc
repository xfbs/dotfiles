# ~/.bashrc
#
# Interactive bash shells. Environment variables belong in ~/.profile.
#
# Order: system config first, then our own defaults (which override it), then
# untracked per-machine additions from ~/.bashrc.d.

# System config (Fedora, macOS). Debian/Ubuntu read /etc/bash.bashrc
# themselves. Sourced before the interactive check, because on Fedora it also
# sets up things like Nix for non-interactive shells (e.g. `ssh host cmd`).
if [ -f /etc/bashrc ]; then
    . /etc/bashrc
fi

# Everything below only makes sense for interactive shells
case $- in
    *i*) ;;
    *) return ;;
esac

# History
HISTSIZE=10000
HISTFILESIZE=20000
HISTCONTROL=ignoreboth   # skip duplicates and commands starting with a space
shopt -s histappend      # append to the history file instead of overwriting

# Shell options
shopt -s checkwinsize               # update LINES/COLUMNS after each command
shopt -s globstar 2>/dev/null       # ** matches recursively (bash 4+)

# Colours: GNU ls uses --color, BSD/macOS ls uses CLICOLOR
if ls --color=auto -d . >/dev/null 2>&1; then
    alias ls='ls --color=auto'
else
    export CLICOLOR=1
fi
alias grep='grep --color=auto'

# Programmable completion. Fedora loads it via /etc/bashrc; elsewhere, find it
# (Homebrew, FreeBSD pkg, Debian/Ubuntu).
if [ -z "$BASH_COMPLETION_VERSINFO" ]; then
    for f in "${HOMEBREW_PREFIX:-/nonexistent}/etc/profile.d/bash_completion.sh" \
             /usr/local/share/bash-completion/bash_completion.sh \
             /usr/share/bash-completion/bash_completion; do
        if [ -r "$f" ]; then
            . "$f"
            break
        fi
    done
    unset f
fi

# Prompt: user@host:dir$ with user@host in bold green (magenta for root),
# in the style of Fedora's bash-color-prompt
if [ "$(tput colors 2>/dev/null || echo 0)" -ge 8 ]; then
    if [ "$EUID" -eq 0 ]; then
        __prompt_color='1;35'
    else
        __prompt_color='1;32'
    fi
    PS1='\[\e['"$__prompt_color"'m\]\u@\h\[\e[0m\]:\w\$ '
    unset __prompt_color
else
    PS1='\u@\h:\w\$ '
fi

# Per-machine additions (not tracked in the dotfiles repo)
if [ -d ~/.bashrc.d ]; then
    for rc in ~/.bashrc.d/*; do
        if [ -f "$rc" ]; then
            . "$rc"
        fi
    done
fi
unset rc

# aliases
alias la="ls -lah"
