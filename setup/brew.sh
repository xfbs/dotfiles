#!/usr/bin/env bash
# Homebrew, the package manager the other scripts use on macOS.
#
# Homebrew's installer asks for your password and for confirmation, and also
# installs the Xcode Command Line Tools if they are missing. It suggests adding
# `brew shellenv` to your shell profile: ~/.profile already does that.
#
# --update has nothing to do here: `brew upgrade` updates Homebrew itself. And
# --remove leaves Homebrew alone, since every brew package would go with it.

. "$(dirname "$0")/lib.sh"

[ "$OS" = macos ] || unsupported "Homebrew is only set up on macOS"

if removing; then
    warn "not removing Homebrew: use its uninstall script, https://github.com/Homebrew/install"
    exit 0
fi

if updating; then
    exit 0
fi

if have brew; then
    log "Homebrew is already installed"
else
    log "installing Homebrew"
    if [ -n "${SETUP_DRY_RUN:-}" ]; then
        run bash "< https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh"
    else
        # Downloaded first, so a failed download stops here, instead of
        # running an empty or partial script.
        installer=$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)
        bash -c "$installer"
    fi
fi
