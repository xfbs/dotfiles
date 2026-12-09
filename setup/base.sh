#!/usr/bin/env bash
# Base packages: everyday command-line tools.
#
# One package per entry, overrides for platforms where it differs, see
# package_install in lib.sh. cargo: entries need `setup.sh rust` to have run.

. "$(dirname "$0")/lib.sh"

packages=(
    # shells
    bash
    bash-completion,brew=bash-completion@2
    brush,fedora=cargo:brush,debian=cargo:brush,freebsd=cargo:brush

    # git
    git
    git-lfs
    gnupg,fedora=gnupg2

    # terminal
    fd-find,brew=fd  # Debian names the command fdfind, see below
    htop
    pv
    ripgrep
    tmux
    vim

    # scripting
    jq
    python3
    ruby
    sqlite3,fedora=sqlite,brew=-

    # networking
    curl,brew=-
    magic-wormhole.rs,fedora=cargo:magic-wormhole-cli,debian=cargo:magic-wormhole-cli,freebsd=cargo:magic-wormhole-cli
    openssh,fedora=openssh-clients,debian=openssh-client,freebsd=-
    tailscale,debian=-  # not packaged for Debian

    # utilities
    stow
    tree

    # compression
    unzip,freebsd=-,brew=-
    xz,debian=xz-utils,freebsd=-
    zstd,freebsd=-
    brotli
)

package_install "${packages[@]}"

# Debian installs fd as `fdfind` (an older package took the name). Link it
# as `fd` in ~/.local/bin, which ~/.profile puts on PATH.
# Checks the file too: ~/.local/bin may not be on PATH yet (e.g. as root, or
# before .profile is stowed), and then `have fd` misses an existing link.
fd_link="$HOME/.local/bin/fd"
if removing && [ "$OS" = debian ] && [ -L "$fd_link" ]; then
    log "removing the fd link"
    run rm "$fd_link"
fi
if installing && [ "$OS" = debian ] && ! have fd && have fdfind \
    && [ ! -e "$fd_link" ] && [ ! -L "$fd_link" ]; then
    log "linking fdfind as fd"
    run mkdir -p "$HOME/.local/bin"
    run ln -s "$(command -v fdfind)" "$fd_link"
fi
unset fd_link

if installing && [ "$OS" = debian ]; then
    warn "tailscale is not packaged for Debian and was not installed."
fi
