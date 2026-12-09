#!/usr/bin/env bash
# Writing and publishing: books, documents and static sites.
#
# On Linux, most of these are built with cargo: run setup.sh rust first.

. "$(dirname "$0")/lib.sh"

packages=(
    mdbook,debian=cargo:mdbook
    typst,fedora=cargo:typst-cli,debian=cargo:typst-cli
    zola,fedora=-,debian=-  # built from its repository below
)

package_install "${packages[@]}"

# zola isn't packaged for Fedora or Debian, and the `zola` crate on crates.io
# is a placeholder, so build it from the project's repository instead.
zola_git=https://github.com/getzola/zola
if [ "$OS" = fedora ] || [ "$OS" = debian ]; then
    if installing; then
        if have zola; then
            :
        elif have_cargo; then
            log "installing zola"
            run cargo install --locked --git "$zola_git"
        else
            skip_cargo zola
        fi
    elif cargo_installed zola; then
        if updating; then
            # cargo rebuilds it only if the repository has new commits.
            log "updating zola"
            run cargo install --locked --git "$zola_git"
        else
            log "removing zola"
            run cargo uninstall zola
        fi
    fi
fi
