# ~/.profile
#
# Login environment. Read by sh-compatible login shells, and by bash through
# ~/.bash_profile. Keep this POSIX sh and limited to environment variables.

# the ordering of the path setup blocks matters. every path setup call prepends
# it's path to $PATH, meaning that the one called last wins.

# Setup homebrew
for brew in /opt/homebrew/bin/brew /usr/local/bin/brew /home/linuxbrew/.linuxbrew/bin/brew; do
    if [ -x "$brew" ]; then
        eval "$("$brew" shellenv)"
        break
    fi
done
unset brew

# Rust toolchain (rustup)
if [ -f "$HOME/.cargo/env" ]; then
    . "$HOME/.cargo/env"
fi

# Lean toolchain (elan)
if [ -d "$HOME/.elan/bin" ]; then
    case ":$PATH:" in
        *":$HOME/.elan/bin:"*) ;;
        *) PATH="$HOME/.elan/bin:$PATH" ;;
    esac
    export PATH
fi

# User binaries in ~/.local/bin
case ":$PATH:" in
    *":$HOME/.local/bin:"*) ;;
    *) PATH="$HOME/.local/bin:$PATH" ;;
esac
export PATH

# Cache Rust builds with sccache, if installed.
if command -v sccache >/dev/null 2>&1; then
    export RUSTC_WRAPPER=sccache
fi

# Set vim as the default editor.
export EDITOR=vim
export VISUAL=vim

# Man pages are read more easily with a sensible width.
export MANWIDTH=100

# Don't phone home (applies to Go)
export DISABLE_TELEMETRY=1

# User less pager
export PAGER=less

# Show colors, quit if output fits on screen, keep output on screen after quitting.
export LESS='-R -F -X'

# Machine-specific environment (not tracked in the dotfiles repo)
if [ -f "$HOME/.profile.local" ]; then
    . "$HOME/.profile.local"
fi
