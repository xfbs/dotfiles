# Login profile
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

# Android SDK
if [ -d "$HOME/.local/share/android/sdk" ]; then
    # user XDG-paths (preferred on Linux)
    export ANDROID_HOME="$HOME/.local/share/android/sdk"
    export ANDROID_USER_HOME="$HOME/.local/share/android/user"
    export ANDROID_AVD_HOME="$ANDROID_USER_HOME/avd"
elif [ -d "$HOME/Library/Android/sdk" ]; then
    export ANDROID_HOME="$HOME/Library/Android/sdk"
fi
if [ -n "${ANDROID_HOME:-}" ]; then
    for dir in "$ANDROID_HOME/emulator" "$ANDROID_HOME/platform-tools" "$ANDROID_HOME/cmdline-tools/latest/bin"; do
        case ":$PATH:" in
            *":$dir:"*) ;;
            *) PATH="$dir:$PATH" ;;
        esac
    done
    unset dir
    export PATH
fi

# Java: on macOS, use Temurin 21 (see setup/android.sh), if installed.
if [ -d /Library/Java/JavaVirtualMachines/temurin-21.jdk/Contents/Home ]; then
    export JAVA_HOME=/Library/Java/JavaVirtualMachines/temurin-21.jdk/Contents/Home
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
    # Listen on a socket in the runtime folder instead of a TCP port on
    # localhost. The sandbox hides that folder, so code in it can't reach the
    # server (which runs proc macros, outside the sandbox).
    if [ -n "${XDG_RUNTIME_DIR:-}" ]; then
        export SCCACHE_SERVER_UDS="$XDG_RUNTIME_DIR/sccache.sock"
    fi
fi

# Go: keep GOPATH out of the home folder.
export GOPATH="$HOME/.local/share/go"
export GOMODCACHE="$HOME/.cache/go/mod"
export GOBIN="$HOME/.local/bin"

# Claude: keep claude config under XGD_CONFIG
export CLAUDE_CONFIG_DIR="$HOME/.config/claude"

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
