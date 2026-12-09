#!/usr/bin/env bash
# Nix, through the Determinate Systems installer: the same setup on Linux and
# macOS, a clean uninstall (/nix/nix-installer uninstall), and an upgrade
# command. It changes system files (/etc/bashrc, /etc/profile.d, ...), not
# these dotfiles. Open a new shell after the first install.

. "$(dirname "$0")/lib.sh"

[ "$OS" != freebsd ] || unsupported "Nix is not supported on FreeBSD"

if [ -e /nix/receipt.json ] || [ -d /nix/store ]; then
    # Absolute path: sudo's PATH may not include /usr/local/bin.
    if have determinate-nixd; then
        log "updating Determinate Nix"
        as_root "$(command -v determinate-nixd)" upgrade
    else
        log "Nix is installed, but not by the Determinate installer: not updating it"
    fi
else
    log "installing Determinate Nix"
    if [ -n "${SETUP_DRY_RUN:-}" ]; then
        run sh -s -- install --no-confirm "< https://install.determinate.systems/nix"
    else
        curl -fsSL https://install.determinate.systems/nix | sh -s -- install --no-confirm
    fi
fi
