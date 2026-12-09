#!/usr/bin/env bash
# Claude Code, on its `latest` channel: every release as soon as it ships.
#
# On macOS from the Homebrew cask, on Fedora and Debian from Anthropic's signed
# package repositories. These don't update themselves, so this script upgrades
# Claude Code on every run. On Debian, the signing key is checked against the
# fingerprint from the Claude Code docs (key_fpr) before apt trusts it; dnf
# fetches the key itself on first install.

. "$(dirname "$0")/lib.sh"

[ "$OS" != freebsd ] || unsupported "Claude Code has no builds for FreeBSD"

key_url=https://downloads.claude.ai/keys/claude-code.asc
key_fpr=31DDDE24DDFAB679F42D7BD2BAA929FF1A7ECACE

# write_root_file PATH CONTENT: write a system file, unless it already has
# exactly this content. Returns 1 when nothing changed.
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

case "$OS" in
    macos)
        if brew list --cask claude-code@latest >/dev/null 2>&1; then
            log "upgrading Claude Code"
            run brew upgrade --cask claude-code@latest
        else
            log "installing Claude Code"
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

        if rpm -q claude-code >/dev/null 2>&1; then
            log "upgrading Claude Code"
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
            log "adding the Claude Code signing key"
            if [ -n "${SETUP_DRY_RUN:-}" ]; then
                run curl -fsSL "$key_url" -o "$keyring"
            else
                tmp=$(mktemp)
                curl -fsSL "$key_url" -o "$tmp"
                fprs=$(gpg --show-keys --with-colons "$tmp" | awk -F: '$1 == "fpr" { print $10 }' || true)
                if [ "$fprs" != "$key_fpr" ]; then
                    rm -f "$tmp"
                    die "the downloaded Claude Code key has fingerprint '$fprs', expected $key_fpr"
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
