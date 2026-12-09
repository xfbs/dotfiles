#!/usr/bin/env bash
# Embedded development: cross toolchains, Rust targets, flashing and debugging.
#
# Needs Rust: run setup.sh rust first.
#
# Using a debug probe without root on Linux needs probe-rs's udev rules in
# /etc/udev/rules.d; see the probe-rs documentation. Not done here.

. "$(dirname "$0")/lib.sh"

# Pick up rustup even if ~/.cargo/bin isn't on PATH yet.
if [ -f "$HOME/.cargo/env" ]; then
    . "$HOME/.cargo/env"
fi
# Without rustup there is nothing to update or remove.
if ! have rustup; then
    installing || exit 0
    die "rustup is not installed: run setup.sh rust first"
fi

packages=(
    # ARM bare-metal C toolchain; newlib is its C library
    arm-none-eabi-gcc-cs,debian=gcc-arm-none-eabi,freebsd=arm-none-eabi-gcc,brew=arm-none-eabi-gcc
    arm-none-eabi-binutils-cs,debian=binutils-arm-none-eabi,freebsd=arm-none-eabi-binutils,brew=arm-none-eabi-binutils
    arm-none-eabi-newlib,debian=libnewlib-arm-none-eabi,freebsd=-,brew=-

    # flashing and debugging
    dfu-util
    openocd
    picotool,fedora=-  # not packaged for Fedora; probe-rs or elf2uf2-rs flash RP boards
    tio  # serial console: tio /dev/ttyACM0

    # build dependencies
    systemd-devel,debian=libudev-dev,freebsd=-,brew=-  # libudev, for probe-rs on Linux
)

package_install "${packages[@]}"

targets=(
    thumbv6m-none-eabi            # Cortex-M0/M0+: RP2040
    thumbv7em-none-eabihf         # Cortex-M4F/M7: STM32F4, nRF52
    thumbv8m.main-none-eabihf     # Cortex-M33: RP2350
    riscv32imac-unknown-none-elf  # RISC-V: RP2350's Hazard3 cores, ESP32-C6
)

# Targets are updated by `rustup update` and removed with rustup.
if installing; then
    for target in "${targets[@]}"; do
        log "installing target $target"
        run rustup target add "$target"
    done
fi

tools=(
    cargo-binutils  # cargo size, cargo objdump (uses llvm-tools from rust.sh)
    elf2uf2-rs      # flash RP boards over USB, without a probe
    flip-link       # linker that turns stack overflows into a clean crash
    probe-rs-tools  # probe-rs, cargo-flash, cargo-embed
)

cargo_install "${tools[@]}"
