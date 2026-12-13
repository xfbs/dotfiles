#!/usr/bin/env bash
# Tailscale.
#
# On Fedora and Debian, from Tailscale's own repository: the version in the
# Fedora repos is slightly outdated, and Debian has none. System upgrades then
# keep it current.
#
# --remove takes the package and the repository with it on Fedora and Debian.
# Elsewhere tailscale is a system package, which stays.

. "$(dirname "$0")/lib.sh"

case "$OS" in
    macos|freebsd)
        package_install tailscale
        exit 0
        ;;
esac

url=https://pkgs.tailscale.com/stable
repo=/etc/yum.repos.d/tailscale.repo
# The list file refers to the keyring by this path.
keyring=/usr/share/keyrings/tailscale-archive-keyring.gpg
list=/etc/apt/sources.list.d/tailscale.list

# fetch_root_file URL PATH: download a system file.
fetch_root_file() {
    if [ -n "${SETUP_DRY_RUN:-}" ]; then
        run curl -fsSL "$1" -o "$2"
        return 0
    fi
    local tmp
    tmp=$(mktemp)
    curl -fsSL "$1" -o "$tmp"
    as_root install -D -m 0644 "$tmp" "$2"
    rm -f "$tmp"
}

# Check if tailscale is installed.
installed() {
    case "$OS" in
        fedora) rpm -q tailscale ;;
        debian) dpkg -s tailscale ;;
    esac >/dev/null 2>&1
}

if removing; then
    if installed; then
        log "removing tailscale"
        case "$OS" in
            fedora) as_root dnf remove -y tailscale ;;
            debian) as_root apt-get remove -y tailscale ;;
        esac
    fi
    for file in "$repo" "$keyring" "$list"; do
        if [ -f "$file" ]; then
            as_root rm -f "$file"
        fi
    done
    exit 0
fi

# The system upgrade already updated it from the repository.
if updating; then
    exit 0
fi

case "$OS" in
    fedora)
        if [ ! -f "$repo" ]; then
            log "adding the tailscale repository"
            as_root dnf config-manager addrepo --from-repofile="$url/fedora/tailscale.repo"
        fi

        # dnf install leaves an installed package alone, and it may still be
        # the one from the Fedora repos.
        if installed; then
            log "upgrading tailscale"
            as_root dnf upgrade -y tailscale
        else
            package_install tailscale
        fi
        ;;

    debian)
        if [ ! -f "$keyring" ] || [ ! -f "$list" ]; then
            [ -n "${VERSION_CODENAME:-}" ] || die "cannot detect the release codename for the tailscale repository"

            # Ubuntu has its own tree, everything else uses the Debian one.
            case "${ID:-}" in
                ubuntu) url=$url/ubuntu/$VERSION_CODENAME ;;
                *) url=$url/debian/$VERSION_CODENAME ;;
            esac

            have curl || package_install curl
            log "adding the tailscale repository"
            fetch_root_file "$url.noarmor.gpg" "$keyring"
            fetch_root_file "$url.tailscale-keyring.list" "$list"

            # A new repository needs a fresh package index.
            unset SETUP_APT_UPDATED
        fi

        # apt-get install also upgrades an installed package.
        package_install tailscale
        ;;
esac
