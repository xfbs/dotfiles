#!/usr/bin/env bash
# Rust toolchain (rustup) and cargo-installed tools.

. "$(dirname "$0")/lib.sh"

# Pick up an existing rustup install even if PATH isn't set up yet.
if [ -f "$HOME/.cargo/env" ]; then
    . "$HOME/.cargo/env"
fi

# If we are removing, use rustup to do so, and exit. This will remove
# ~/.rustup and ~/.cargo.
if removing; then
    if have rustup; then
        log "removing rustup, Rust toolchains and cargo tools"
        # --no-modify-path prevents it from editing ~/.profile, which already
        # has auto-detection for the presence of cargo/rustup.
        run rustup self uninstall -y --no-modify-path
    fi
    exit 0
fi

# If we don't have rustup, and we're in update mode, there is nothing to do.
if updating && ! have rustup; then
    exit 0
fi

# rustc needs a compiler and a linker
if [ "$OS" = macos ]; then
    xcode-select -p >/dev/null 2>&1 || die "install the Xcode Command Line Tools first: xcode-select --install"
else
    have cc || package_install gcc
fi

# Compiler cache. Install and setup the env now. Long-term, the env is
# configured in ~/.profile, but adding it here may speed up installation.
have sccache || package_install sccache
if have sccache; then
    export RUSTC_WRAPPER=sccache
fi

# mold linker.
have mold || package_install mold,brew=-

# Install rustup if it doesn't exist.
if ! have rustup; then
    have curl || package_install curl

    log "installing rustup"
    if [ -n "${SETUP_DRY_RUN:-}" ]; then
        # --no-modify-path skips writing into .profile
        run sh -s -- -y --no-modify-path "< https://sh.rustup.rs"
    else
        curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y --no-modify-path
        . "$HOME/.cargo/env"
    fi
else
    # Update rustup, if it exists already.
    log "updating rustup"
    run rustup update
fi

components=(
    # Needed by cargo-llvm-cov
    llvm-tools-preview
)

targets=(
    # WebAssembly
    wasm32-unknown-unknown

    # Linux amd64 and arm64 with glibc and musl
    x86_64-unknown-linux-musl
    x86_64-unknown-linux-gnu
    aarch64-unknown-linux-musl
    aarch64-unknown-linux-gnu

    # Apple
    aarch64-apple-darwin

    # Windows
    x86_64-pc-windows-gnullvm

    # FreeBSD
    x86_64-unknown-freebsd
)

# Add components and targets if we are in installing mode.
if installing; then
    for component in "${components[@]}"; do
        log "installing component $component"
        run rustup component add "$component"
    done

    for target in "${targets[@]}"; do
        log "installing target $target"
        run rustup target add "$target"
    done
fi

tools=(
    #cargo-mutants
    cargo-bloat
    cargo-deb
    cargo-deny
    cargo-expand
    cargo-fuzz
    cargo-generate-rpm
    cargo-hack
    cargo-insta
    cargo-leptos
    cargo-llvm-cov
    cargo-msrv
    cargo-nextest
    cargo-semver-checks
    cargo-zigbuild
    flamegraph
    taplo-cli
    trunk
)

# Fine to run even when not in installing mode, because it checks internally
# which mode we're in, and only updates existing things if we're not in install
# mode.
cargo_install "${tools[@]}"
