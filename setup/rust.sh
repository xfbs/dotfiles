#!/usr/bin/env bash
# Rust toolchain (rustup) and cargo-installed tools.

. "$(dirname "$0")/lib.sh"

# rustc needs a compiler and a linker
if [ "$OS" = macos ]; then
    xcode-select -p >/dev/null 2>&1 || die "install the Xcode Command Line Tools first: xcode-select --install"
else
    have cc || package_install gcc
fi

# compiler cache.
have sccache || package_install sccache
export RUSTC_WRAPPER=sccache

# mold linker.
have mold || package_install mold brew=-

# pick up an existing rustup install even if PATH isn't set up yet.
if [ -f "$HOME/.cargo/env" ]; then
    . "$HOME/.cargo/env"
fi

# install rustup if it doesn't exist.
if ! have rustup; then
    log "installing curl"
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
    log "updating rustup"
    run rustup update
fi

# needed by cargo-llvm-cov
run rustup component add llvm-tools-preview

targets=(
    # wasm
    wasm32-unknown-unknown

    # linux amd64 + arm64 with glibc+musl
    x86_64-unknown-linux-musl
    x86_64-unknown-linux-gnu
    aarch64-unknown-linux-musl
    aarch64-unknown-linux-gnu

    # embedded
    thumbv6m-none-eabi
    thumbv8m.main-none-eabihf

    # apple
    aarch64-apple-darwin

    # windows
    x86_64-pc-windows-gnullvm

    # freebsd
    x86_64-unknown-freebsd
)

log "installing targets"
for target in "${targets[@]}"; do
    log "installing target $target"
    run rustup target add "$target"
done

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

log "installing cargo tools"
for tool in "${tools[@]}"; do
    log "installing $tool"
    run cargo install --locked "$tool"
done
