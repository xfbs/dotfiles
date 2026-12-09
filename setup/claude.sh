#!/usr/bin/env bash
# Claude Code, on the latest release channel.

. "$(dirname "$0")/lib.sh"

[ "$OS" != freebsd ] || unsupported "claude-code has no builds for FreeBSD"

key_url=https://downloads.claude.ai/keys/claude-code.asc
key_fpr=31DDDE24DDFAB679F42D7BD2BAA929FF1A7ECACE

# write_root_file PATH CONTENT
#
# Write a system file, unless it already has exactly this content. Returns 1
# when nothing changed.
write_root_file() {
    if [ -f "$1" ] && [ "$(cat "$1")" = "$2" ]; then
        return 1
    fi
    log "writing $1"
    if [ -n "${SETUP_DRY_RUN:-}" ]; then
        printf '+ tee %s <<EOF\n%s\nEOF\n' "$1" "$2" >&2
    else
        printf '%s\n' "$2" | as_root tee "$1" >/dev/null
    fi
}

# Check if claude-code is installed.
installed() {
    case "$OS" in
        macos) brew list --cask claude-code@latest ;;
        fedora) rpm -q claude-code ;;
        debian) dpkg -s claude-code ;;
    esac >/dev/null 2>&1
}

# Removes the package and the repository with it.
if removing; then
    case "$OS" in
        macos)
            if installed; then
                log "removing claude-code"
                run brew uninstall --cask claude-code@latest
            fi
            ;;
        fedora)
            if installed; then
                log "removing claude-code"
                as_root dnf remove -y claude-code
            fi
            if [ -f /etc/yum.repos.d/claude-code.repo ]; then
                as_root rm -f /etc/yum.repos.d/claude-code.repo
            fi
            ;;
        debian)
            if installed; then
                log "removing claude-code"
                as_root apt-get remove -y claude-code
            fi
            for file in /etc/apt/sources.list.d/claude-code.list /etc/apt/keyrings/claude-code.asc; do
                if [ -f "$file" ]; then
                    as_root rm -f "$file"
                fi
            done
            ;;
    esac
    exit 0
fi

# On Linux, the system upgrade already updated it from the repository.
if updating; then
    if [ "$OS" = macos ] && installed; then
        log "upgrading claude-code"
        run brew upgrade --cask claude-code@latest
    fi
    exit 0
fi

case "$OS" in
    macos)
        if installed; then
            log "upgrading claude-code"
            run brew upgrade --cask claude-code@latest
        else
            log "installing claude-code"
            run brew install --cask claude-code@latest
        fi
        ;;

    fedora)
        write_root_file /etc/yum.repos.d/claude-code.repo "[claude-code]
name=Claude Code
baseurl=https://downloads.claude.ai/claude-code/rpm/latest
enabled=1
gpgcheck=1
gpgkey=$key_url" || true

        if installed; then
            log "upgrading claude-code"
            as_root dnf upgrade -y claude-code
        else
            package_install claude-code
        fi
        ;;

    debian)
        have curl || package_install curl
        have gpg || package_install gnupg

        # Download the key, and only trust it if it is the one key with the
        # documented fingerprint.
        keyring=/etc/apt/keyrings/claude-code.asc
        if [ ! -f "$keyring" ]; then
            log "adding the claude-code signing key"
            if [ -n "${SETUP_DRY_RUN:-}" ]; then
                run curl -fsSL "$key_url" -o "$keyring"
            else
                tmp=$(mktemp)
                curl -fsSL "$key_url" -o "$tmp"
                fprs=$(gpg --show-keys --with-colons "$tmp" | awk -F: '$1 == "fpr" { print $10 }' || true)
                if [ "$fprs" != "$key_fpr" ]; then
                    rm -f "$tmp"
                    die "the downloaded claude-code key has fingerprint '$fprs', expected $key_fpr"
                fi
                as_root install -d -m 0755 /etc/apt/keyrings
                as_root install -m 0644 "$tmp" "$keyring"
                rm -f "$tmp"
            fi
        fi

        # A new or changed repository needs a fresh package index.
        if write_root_file /etc/apt/sources.list.d/claude-code.list \
            "deb [signed-by=$keyring] https://downloads.claude.ai/claude-code/apt/latest latest main"; then
            unset SETUP_APT_UPDATED
        fi

        # apt-get install also upgrades an installed package.
        package_install claude-code
        ;;
esac
