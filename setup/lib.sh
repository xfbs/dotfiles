# setup/lib.sh
#
# Shared helpers for the setup scripts. Source it, don't run it:
#
#     . "$(dirname "$0")/lib.sh"
#
# Must stay compatible with bash 3.2 (macOS /bin/bash): no associative
# arrays, no mapfile, and guard empty array expansions under `set -u`.
#
# Set SETUP_DRY_RUN=1 to print commands instead of running them.

set -euo pipefail

log() { printf '\033[1;34m==>\033[0m %s\n' "$*" >&2; }
die() { printf '\033[1;31merror:\033[0m %s\n' "$*" >&2; exit 1; }
have() { command -v "$1" >/dev/null 2>&1; }

# Run a command, or just print it in dry-run mode.
run() {
    if [ -n "${SETUP_DRY_RUN:-}" ]; then
        printf '+ %s\n' "$*" >&2
    else
        "$@"
    fi
}

# Run a command as root: directly if we already are root, else via sudo or
# doas (FreeBSD has neither in its base system).
as_root() {
    if [ "$(id -u)" -eq 0 ]; then
        run "$@"
    elif have sudo; then
        run sudo "$@"
    elif have doas; then
        run doas "$@"
    else
        die "need root: install sudo or doas, or run as root"
    fi
}

# Detect the platform: OS is one of macos, freebsd, fedora, debian.
case "$(uname -s)" in
    Darwin)
        OS=macos
        ;;
    FreeBSD)
        OS=freebsd
        ;;
    Linux)
        [ -r /etc/os-release ] || die "cannot detect Linux distribution"
        # shellcheck disable=SC1091
        . /etc/os-release
        case " ${ID:-} ${ID_LIKE:-} " in
            *" fedora "*) OS=fedora ;;
            *" debian "*) OS=debian ;;
            *) die "unsupported Linux distribution: ${ID:-unknown}" ;;
        esac
        ;;
    *)
        die "unsupported OS: $(uname -s)"
        ;;
esac
export OS

# Make Homebrew usable in non-login shells on macOS.
if [ "$OS" = macos ] && ! have brew; then
    for _brew in /opt/homebrew/bin/brew /usr/local/bin/brew; do
        if [ -x "$_brew" ]; then
            eval "$("$_brew" shellenv)"
            break
        fi
    done
    unset _brew
fi

# Run `apt-get update` at most once per setup run (child scripts inherit it).
apt_update() {
    if [ -z "${SETUP_APT_UPDATED:-}" ]; then
        as_root apt-get update
        export SETUP_APT_UPDATED=1
    fi
}

# package_install NAME... [fedora=X] [debian=Y] [freebsd=W] [brew=Z]
#
# Install packages with the platform's package manager. Plain arguments are
# the default names. An override for the current platform replaces *all*
# default names of this call, so give packages with differing names their own
# call. Overrides can list several packages separated by commas; "-" skips
# the call on that platform.
#
# (Not named `pkg`: that is FreeBSD's package manager, which this calls.)
#
#     package_install tmux vim git
#     package_install openssl-devel debian=libssl-dev freebsd=- brew=openssl
#     package_install valgrind brew=-
#     package_install gtk4-devel debian=libgtk-4-dev freebsd=gtk4 brew=gtk4
package_install() {
    local key
    case "$OS" in
        macos) key=brew ;;
        *) key=$OS ;;
    esac

    local names=() override="" arg
    for arg in "$@"; do
        case "$arg" in
            fedora=*|debian=*|freebsd=*|brew=*)
                if [ "${arg%%=*}" = "$key" ]; then
                    override=${arg#*=}
                fi
                ;;
            *)
                names+=("$arg")
                ;;
        esac
    done

    if [ -n "$override" ]; then
        [ "$override" = "-" ] && return 0
        local IFS=,
        # shellcheck disable=SC2206
        names=($override)
        unset IFS
    fi

    [ "${#names[@]}" -gt 0 ] || return 0

    case "$OS" in
        fedora)
            as_root dnf install -y "${names[@]}"
            ;;
        debian)
            apt_update
            as_root env DEBIAN_FRONTEND=noninteractive apt-get install -y "${names[@]}"
            ;;
        freebsd)
            # ASSUME_ALWAYS_YES: on a fresh system, pkg bootstraps itself
            # on first use and would otherwise stop to ask.
            as_root env ASSUME_ALWAYS_YES=yes pkg install -y "${names[@]}"
            ;;
        macos)
            have brew || die "Homebrew is not installed; run setup/brew.sh first"
            run brew install "${names[@]}"
            ;;
    esac
}
