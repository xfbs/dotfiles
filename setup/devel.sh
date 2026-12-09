#!/usr/bin/env bash
# Development tools and libraries.
#
# One package per entry, overrides for platforms where it differs, see
# package_install in lib.sh. FreeBSD and Homebrew ship headers with the main
# package, so -devel/-dev libraries are skipped there.

. "$(dirname "$0")/lib.sh"

packages=(
    # compilers
    clang,freebsd=-,brew=-  # FreeBSD base and Xcode ship clang
    gcc
    llvm

    # languages
    #deno,fedora=cargo:deno,debian=cargo:deno  # long build: V8 bindings
    golang,debian=golang-go,freebsd=go,brew=go
    pnpm
    zig

    # build systems
    cmake
    just
    ninja-build,freebsd=ninja,brew=ninja
    pkgconf-pkg-config,debian=pkgconf,freebsd=pkgconf,brew=pkgconf

    # debugging and analysis
    gdb,brew=-  # brew's gdb doesn't work on Apple Silicon
    lcov
    lldb,freebsd=-,brew=-  # in FreeBSD base and Xcode
    lsof,brew=-  # macOS ships it
    ltrace,freebsd=-,brew=-
    perf,debian=linux-perf,freebsd=-,brew=-  # Linux only; FreeBSD has dtrace/pmcstat
    rr,freebsd=-,brew=-  # needs x86-64 performance counters to run
    strace,freebsd=-,brew=-  # FreeBSD has truss in base
    tokei
    valgrind,brew=-

    # documentation
    doxygen
    graphviz

    # tools
    ShellCheck,debian=shellcheck,freebsd=hs-ShellCheck,brew=shellcheck
    protobuf-compiler,freebsd=protobuf,brew=protobuf
    tree-sitter-cli,debian=cargo:tree-sitter-cli,freebsd=cargo:tree-sitter-cli

    # forges
    gh,debian=-  # Debian: from GitHub's apt repository, below
    glab

    # libraries
    musl-gcc,debian=musl-tools,freebsd=-,brew=-  # for Rust's *-linux-musl targets
    openssl-devel,debian=libssl-dev,freebsd=-,brew=openssl
    python3-devel,debian=python3-dev,freebsd=-,brew=-
    sqlite-devel,debian=libsqlite3-dev,freebsd=-,brew=-
)

package_install "${packages[@]}"

# gh isn't in Debian's own repositories: add GitHub's, then install it.
if [ "$OS" = debian ] && ! have gh; then
    log "adding GitHub CLI apt repository"
    keyring=/etc/apt/keyrings/githubcli-archive-keyring.gpg
    tmp=$(mktemp -d)

    run curl -fsSL -o "$tmp/keyring.gpg" https://cli.github.com/packages/githubcli-archive-keyring.gpg
    echo "deb [arch=$(dpkg --print-architecture) signed-by=$keyring] https://cli.github.com/packages stable main" \
        > "$tmp/github-cli.list"
    as_root install -D -m 644 "$tmp/keyring.gpg" "$keyring"
    as_root install -m 644 "$tmp/github-cli.list" /etc/apt/sources.list.d/github-cli.list
    rm -rf "$tmp"

    # The package lists were already fetched this run, before the new repo.
    unset SETUP_APT_UPDATED
    package_install gh
    unset keyring tmp
fi

