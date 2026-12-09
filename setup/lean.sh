#!/usr/bin/env bash
# Lean theorem prover, through elan, its toolchain manager.
#
# elan installs into ~/.elan, which ~/.profile puts on PATH. Lean toolchains
# are downloaded per project, from each project's lean-toolchain file, so only
# elan itself needs keeping up to date.

. "$(dirname "$0")/lib.sh"

[ "$OS" != freebsd ] || unsupported "Lean has no builds for FreeBSD"

# Not `elan self uninstall`: it may edit ~/.profile.
if removing; then
    if [ -d "$HOME/.elan" ]; then
        log "removing elan and Lean toolchains"
        run rm -rf "$HOME/.elan"
    fi
    exit 0
fi

# Pick up elan even if ~/.elan/bin isn't on PATH yet.
if [ -f "$HOME/.elan/env" ]; then
    . "$HOME/.elan/env"
fi

if updating && ! have elan; then
    exit 0
fi

# --no-modify-path: ~/.profile already sets up PATH for elan.
if ! have elan; then
    log "installing elan"
    have curl || package_install curl
    if [ -n "${SETUP_DRY_RUN:-}" ]; then
        run sh -s -- -y --no-modify-path "< https://elan.lean-lang.org/elan-init.sh"
    else
        curl -sSf https://elan.lean-lang.org/elan-init.sh | sh -s -- -y --no-modify-path
        . "$HOME/.elan/env"
    fi
else
    log "updating elan"
    run elan self update
fi

if have elan; then
    log "installed $(elan --version)"
fi
