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
#
# Modes, set by setup.sh --update and --remove:
#
#   SETUP_UPDATE=1  update what is installed, never install anything new.
#   SETUP_REMOVE=1  remove what the scripts installed outside the system
#                   package manager. System packages stay.
#
# package_install and cargo_install follow the mode on their own. Scripts
# with their own installers check `updating` and `removing` at the top.

set -euo pipefail

log() { printf '\033[1;34m==>\033[0m %s\n' "$*" >&2; }
warn() { printf '\033[1;34m==>\033[0m \033[1;33mwarning:\033[0m %s\n' "$*" >&2; }
hint() { printf '\033[1;34m==>\033[0m \033[1;36mhint:\033[0m %s\n' "$*" >&2; }
die() { printf '\033[1;31merror:\033[0m %s\n' "$*" >&2; exit 1; }

# unsupported MESSAGE: this script can't run on this platform. An error when
# run on its own; under `setup.sh all` (SETUP_ALL=1), a warning and a skip.
unsupported() {
    if [ -n "${SETUP_ALL:-}" ]; then
        warn "skipping: $*"
        exit 0
    fi
    die "$*"
}
have() { command -v "$1" >/dev/null 2>&1; }

updating() { [ -n "${SETUP_UPDATE:-}" ]; }
removing() { [ -n "${SETUP_REMOVE:-}" ]; }
installing() { ! updating && ! removing; }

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
        as_root apt-get update -q
        export SETUP_APT_UPDATED=1
    fi
}

# Upgrade all system packages; setup.sh --update runs this once, first.
system_upgrade() {
    log "upgrading system packages"
    case "$OS" in
        fedora)
            as_root dnf upgrade -y
            ;;
        debian)
            apt_update
            as_root env DEBIAN_FRONTEND=noninteractive apt-get full-upgrade -q -y
            ;;
        freebsd)
            as_root env ASSUME_ALWAYS_YES=yes pkg upgrade -y
            ;;
        macos)
            have brew || die "Homebrew is not installed: run setup.sh brew first"
            run brew upgrade
            ;;
    esac
}

# package_install SPEC...
#
# Install packages with the platform's package manager. Each SPEC is one
# package: its default name, optionally followed by comma-separated overrides
# for platforms where it differs:
#
#     NAME[,fedora=X][,debian=X][,freebsd=X][,brew=X]
#
# An override value is either another package name, "-" to skip the package
# on that platform, or "cargo:CRATE" to build it with `cargo install` there.
# Commas and "=" never occur in package names, so a SPEC needs no quoting.
#
#     package_install git htop ripgrep
#     package_install sqlite3,fedora=sqlite,brew=-
#     package_install typst,fedora=cargo:typst-cli,debian=cargo:typst-cli
#
# All packages go to the package manager in a single call, so one wrong name
# fails the whole call, naming the package. Crates are installed afterwards.
#
# When updating or removing, system packages are left alone (system_upgrade
# updates them) and only the crates are handled, see cargo_install.
#
# (Not named `pkg`: that is FreeBSD's package manager, which this calls.)
package_install() {
    local key
    case "$OS" in
        macos) key=brew ;;
        *) key=$OS ;;
    esac

    local packages=() crates=() spec name value rest field
    for spec in "$@"; do
        name=${spec%%,*}
        case "$name" in
            ""|*=*) die "package spec must start with a package name: '$spec'" ;;
        esac

        # Walk the overrides; the one for this platform wins.
        value=$name
        rest=${spec#"$name"}
        while [ -n "$rest" ]; do
            rest=${rest#,}
            field=${rest%%,*}
            rest=${rest#"$field"}
            case "$field" in
                fedora=?*|debian=?*|freebsd=?*|brew=?*)
                    [ "${field%%=*}" = "$key" ] && value=${field#*=}
                    ;;
                *)
                    die "bad override '$field' in package spec '$spec'"
                    ;;
            esac
        done

        case "$value" in
            -) ;;
            cargo:?*) crates+=("${value#cargo:}") ;;
            *) packages+=("$value") ;;
        esac
    done

    if [ "${#packages[@]}" -gt 0 ] && installing; then
        log "installing packages: ${packages[*]}"
        case "$OS" in
            fedora)
                as_root dnf install -y "${packages[@]}"
                ;;
            debian)
                apt_update
                as_root env DEBIAN_FRONTEND=noninteractive apt-get install -q -y "${packages[@]}"
                ;;
            freebsd)
                # ASSUME_ALWAYS_YES: on a fresh system, pkg bootstraps itself
                # on first use and would otherwise stop to ask.
                as_root env ASSUME_ALWAYS_YES=yes pkg install -y "${packages[@]}"
                ;;
            macos)
                have brew || die "Homebrew is not installed: run setup.sh brew first"
                run brew install "${packages[@]}"
                ;;
        esac
    fi

    if [ "${#crates[@]}" -gt 0 ]; then
        cargo_install "${crates[@]}"
    fi
}

# Packages skipped because cargo is missing, reported once when the script
# exits (see setup_summary). Scripts sourcing this shouldn't set their own
# EXIT trap, or this report is lost.
SKIPPED_CARGO=()

# skip_cargo NAME...: note packages that need cargo but couldn't be built.
skip_cargo() {
    SKIPPED_CARGO+=("$@")
}

setup_summary() {
    [ "${#SKIPPED_CARGO[@]}" -gt 0 ] || return 0
    local list="" name
    for name in "${SKIPPED_CARGO[@]}"; do
        list="${list:+$list, }$name"
    done
    warn "skipped $list because cargo is not available."
    hint "run setup.sh rust first"
}
trap setup_summary EXIT

# have_cargo
#
# True if cargo is usable, loading ~/.cargo/env if it isn't on PATH yet.
have_cargo() {
    if ! have cargo && [ -f "$HOME/.cargo/env" ]; then
        . "$HOME/.cargo/env"
    fi
    have cargo
}

# cargo_installed CRATE: true if CRATE was installed with `cargo install`.
cargo_installed() {
    have_cargo || return 1
    # awk reads all of its input: `grep -q` could stop early and fail the
    # pipeline under pipefail.
    cargo install --list | awk -v crate="$1" '$1 == crate { found = 1 } END { exit !found }'
}

# cargo_install CRATE...
#
# Build and install crates from source. One crate per call: given several,
# cargo only upgrades the first outdated one per run. Without cargo, this
# skips them instead of failing, and they are reported at exit: run
# setup.sh rust, then this script again.
#
# When updating, only crates that are installed get rebuilt (cargo skips
# those that are up to date). When removing, installed crates are uninstalled.
cargo_install() {
    if ! have_cargo; then
        installing && skip_cargo "$@"
        return 0
    fi

    local crate
    for crate in "$@"; do
        if installing; then
            log "installing $crate"
            run cargo install --locked "$crate"
        elif ! cargo_installed "$crate"; then
            continue
        elif updating; then
            log "updating $crate"
            run cargo install --locked "$crate"
        else
            log "removing $crate"
            run cargo uninstall "$crate"
        fi
    done
}
