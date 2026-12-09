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
    pnpm,debian=-  # not packaged for Debian
    zig,debian=-  # not packaged for Debian

    # build systems
    cmake
    just
    meson
    ninja-build,freebsd=ninja,brew=ninja
    pkgconf-pkg-config,debian=pkgconf,freebsd=pkgconf,brew=pkgconf

    # debugging and analysis
    gdb,brew=-  # brew's gdb doesn't work on Apple Silicon
    lcov
    lldb,freebsd=-,brew=-  # in FreeBSD base and Xcode
    lsof,brew=-  # macOS ships it
    ltrace,freebsd=-,brew=-
    perf,debian=linux-perf,freebsd=-,brew=-  # Linux only, FreeBSD has dtrace/pmcstat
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
    gh,debian=-  # not packaged for Debian
    glab

    # libraries
    musl-gcc,debian=musl-tools,freebsd=-,brew=-  # for Rust's *-linux-musl targets
    openssl-devel,debian=libssl-dev,freebsd=-,brew=openssl
    python3-devel,debian=python3-dev,freebsd=-,brew=-
    sqlite-devel,debian=libsqlite3-dev,freebsd=-,brew=-
)

package_install "${packages[@]}"

if installing && [ "$OS" = debian ]; then
    warn "gh, pnpm and zig are not packaged for Debian and were not installed."
fi
