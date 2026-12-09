#!/usr/bin/env bash
# Writing and publishing: books, documents and static sites.
#
# On Linux, most of these are built with cargo: run setup/rust.sh first.

. "$(dirname "$0")/lib.sh"

packages=(
    mdbook,debian=cargo:mdbook
    typst,fedora=cargo:typst-cli,debian=cargo:typst-cli
    zola,fedora=-,debian=-  # built from its repository below
)

package_install "${packages[@]}"

# zola isn't packaged for Fedora or Debian, and the `zola` crate on crates.io
# is a placeholder, so build it from the project's repository instead.
if { [ "$OS" = fedora ] || [ "$OS" = debian ]; } && ! have zola; then
    if have_cargo; then
        log "installing zola"
        run cargo install --locked --git https://github.com/getzola/zola
    else
        skip_cargo zola
    fi
fi
