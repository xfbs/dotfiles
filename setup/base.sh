#!/usr/bin/env bash
# Base packages: everyday command-line tools.
#
# One package per entry, overrides for platforms where it differs, see
# package_install in lib.sh. cargo: entries need setup/rust.sh to have run.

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
    htop
    pv
    ripgrep
    tmux
    vim

    # scripting
    python3
    ruby
    sqlite3,fedora=sqlite,brew=-

    # networking
    curl,brew=-
    magic-wormhole.rs,fedora=cargo:magic-wormhole-cli,debian=cargo:magic-wormhole-cli,freebsd=cargo:magic-wormhole-cli
    openssh,fedora=openssh-clients,debian=openssh-client,freebsd=-
    tailscale,debian=-

    # utilities
    stow
    tree

    # compression
    unzip,freebsd=-,brew=-
    xz,debian=xz-utils,freebsd=-
    zstd,freebsd=-
    brotli

    # writing
    mdbook,debian=cargo:mdbook
    typst,fedora=cargo:typst-cli,debian=cargo:typst-cli
    zola,fedora=-,debian=-  # built from its repository below
)

package_install "${packages[@]}"

# Tailscale's install script sets up their apt repository and key.
if [ "$OS" = debian ] && ! have tailscale; then
    log "installing tailscale"
    if [ -n "${SETUP_DRY_RUN:-}" ]; then
        run sh "< https://tailscale.com/install.sh"
    else
        curl -fsSL https://tailscale.com/install.sh | sh
    fi
fi

# zola isn't packaged for Fedora or Debian, and the `zola` crate on crates.io
# is a placeholder, so build it from the project's repository instead.
if { [ "$OS" = fedora ] || [ "$OS" = debian ]; } && ! have zola; then
    if [ -f "$HOME/.cargo/env" ]; then
        . "$HOME/.cargo/env"
    fi
    have cargo || [ -n "${SETUP_DRY_RUN:-}" ] || die "cargo is not installed; run setup/rust.sh first"
    log "installing zola"
    run cargo install --locked --git https://github.com/getzola/zola
fi
