#!/usr/bin/env bash
# Android development: android command-line tools, Rust targets, cargo-ndk.

. "$(dirname "$0")/lib.sh"

# Set up Android path, depending on the operating system and architecture.
case "$OS/$(uname -m)" in
    fedora/x86_64|debian/x86_64)
        export ANDROID_HOME="$HOME/.local/share/android/sdk"
        export ANDROID_USER_HOME="$HOME/.local/share/android/user"
        ;;
    macos/*)
        export ANDROID_HOME="$HOME/Library/Android/sdk"
        ;;
    *)
        unsupported "the Android SDK is not available for $OS on $(uname -m)"
        ;;
esac

android="$ANDROID_HOME/cmdline-tools/latest/bin/android"
dotfiles="$(dirname "$0")/.."

# On macOS, Android Studio shares the SDK, so it stays.
if removing; then
    cargo_install cargo-ndk
    if [ "$OS" = macos ]; then
        warn "not removing $ANDROID_HOME: Android Studio uses it too"
    elif [ -d "$HOME/.local/share/android" ]; then
        log "removing $HOME/.local/share/android"
        run rm -rf "$HOME/.local/share/android"
    fi
    if [ -L "$HOME/.androidrc" ]; then
        log "unstowing android (~/.androidrc)"
        run stow -D -d "$dotfiles" -t "$HOME" android
    fi
    exit 0
fi

if updating; then
    [ -x "$android" ] || exit 0
    cargo_install cargo-ndk
    log "updating Android CLI and SDK packages"
    run "$android" update
    run "$android" sdk update
    exit 0
fi

# Pick up rustup even if ~/.cargo/bin isn't on PATH yet.
if [ -f "$HOME/.cargo/env" ]; then
    . "$HOME/.cargo/env"
fi
have rustup || die "rustup is not installed: run setup.sh rust first"

# A JDK, for Gradle and the Java-based SDK tools (avdmanager, lint). On macOS,
# Android Studio brings its own.
package_install java-25-openjdk-devel,debian=default-jdk-headless,brew=-
studio_jdk="/Applications/Android Studio.app/Contents/jbr/Contents/Home"
if [ "$OS" = macos ] && [ -z "${JAVA_HOME:-}" ] && [ -d "$studio_jdk" ]; then
    export JAVA_HOME="$studio_jdk"
fi
unset studio_jdk

# Rust
targets=(
    aarch64-linux-android        # phones
    armv7-linux-androideabi      # older 32-bit phones
    x86_64-linux-android         # the emulator
)

for target in "${targets[@]}"; do
    log "installing target $target"
    run rustup target add "$target"
done

cargo_install cargo-ndk

# Make sure the android cli doesn't phone home. Needs to be done before the
# first Android CLI call.
log "stowing android to disable metrics"
run stow -d "$dotfiles" -t "$HOME" android

# Bootstrap: with Google's standalone `android` binary, install the SDK's own
# copy in cmdline-tools/latest, which keeps itself up to date from then on.
# (Not via Google's install.sh: it edits shell profiles and runs the CLI
# once without --no-metrics.)
if [ ! -x "$android" ]; then
    case "$OS/$(uname -m)" in
        macos/arm64) platform=darwin_arm64 ;;
        macos/x86_64) platform=darwin_x86_64 ;;
        *) platform=linux_x86_64 ;;
    esac

    log "installing Android command-line tools"
    have curl || package_install curl
    run mkdir -p "$ANDROID_HOME"
    tmp=$(mktemp -d)
    run curl -fsSL -o "$tmp/android" "https://dl.google.com/android/cli/latest/$platform/android"
    run chmod +x "$tmp/android"
    run "$tmp/android" sdk install cmdline-tools/latest
    rm -rf "$tmp"
    unset tmp platform
fi

# Installed packages are left alone, so this is cheap to repeat.
log "installing Android SDK packages"
run "$android" sdk install \
    cmdline-tools/latest \
    platform-tools \
    emulator

log "updating Android CLI and SDK packages"
run "$android" update
# `sdk install` leaves installed packages as they are: update them too
run "$android" sdk update
