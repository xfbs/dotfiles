#!/usr/bin/env bash
# Android development: android command-line tools, Rust targets, cargo-ndk.

. "$(dirname "$0")/lib.sh"

# setup android path, depending on the os and architecture.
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

# Pick up rustup even if ~/.cargo/bin isn't on PATH yet.
if [ -f "$HOME/.cargo/env" ]; then
    . "$HOME/.cargo/env"
fi
have rustup || die "rustup is not installed. run setup/rust.sh first"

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

# Google's `android` CLI replaces sdkmanager (which now just runs it) and has
# no separate license step. It records usage metrics unless called with
# --no-metrics, which ~/.androidrc from the android stow package adds to every
# call: this script's, your own, and Gradle's. So stow it before the first
# call; if ~/.androidrc exists as a regular file, stow refuses and this stops.
# Don't run `android init`.
log "stowing android (~/.androidrc)"
run stow -d "$(dirname "$0")/.." -t "$HOME" android

# Bootstrap: with Google's standalone `android` binary, install the SDK's own
# copy in cmdline-tools/latest, which keeps itself up to date from then on.
# (Not via Google's install.sh: it edits shell profiles and runs the CLI
# once without --no-metrics.)
android="$ANDROID_HOME/cmdline-tools/latest/bin/android"
if [ ! -x "$android" ]; then
    case "$OS/$(uname -m)" in
        macos/arm64) platform=darwin_arm64 ;;
        macos/x86_64) platform=darwin_x86_64 ;;
        *) platform=linux_x86_64 ;;
    esac

    log "installing Android command-line tools"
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

# `sdk install` leaves installed packages as they are: update them too, and
# the CLI itself. Versioned packages (ndk/VERSION) stay at their version.
log "updating Android CLI and SDK packages"
run "$android" update
run "$android" sdk update
