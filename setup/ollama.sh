#!/usr/bin/env bash
# Ollama, for running language models locally.
#
# On Linux, from ollama's own install script: distribution packages lag far
# behind, and new models often need a recent ollama. The script installs into
# /usr/local, creates an `ollama` system user, and sets up and starts a systemd
# service. With an AMD GPU it also downloads the ROCm bundle, and with an NVIDIA
# GPU it adds NVIDIA's repository and installs CUDA drivers.
#
# It only runs when ollama isn't installed, under --update too: updating
# downloads everything again, so do that by hand (see the hint below).
#
# --remove undoes the install script on Linux, models in /usr/share/ollama
# included. Elsewhere ollama is a system package, which stays.

. "$(dirname "$0")/lib.sh"

case "$OS" in
    macos|freebsd)
        package_install ollama
        exit 0
        ;;
esac

if removing; then
    if [ -x /usr/local/bin/ollama ]; then
        log "removing ollama"
        if [ -f /etc/systemd/system/ollama.service ]; then
            as_root systemctl disable --now ollama
            as_root rm -f /etc/systemd/system/ollama.service
            as_root systemctl daemon-reload
        fi
        as_root rm -rf /usr/local/bin/ollama /usr/local/lib/ollama /usr/share/ollama
        if id ollama >/dev/null 2>&1; then
            as_root userdel ollama
        fi
        if getent group ollama >/dev/null; then
            as_root groupdel ollama
        fi
    fi
    exit 0
fi

# Fedora's own packages would leave a second binary and service around.
if installing && [ "$OS" = fedora ] && rpm -q ollama-base >/dev/null 2>&1; then
    log "removing Fedora's ollama packages"
    as_root dnf remove -y 'ollama*'
fi

if [ -x /usr/local/bin/ollama ]; then
    log "ollama is already installed"
    hint "to update it: curl -fsSL https://ollama.com/install.sh | sh"
elif installing; then
    log "installing ollama"
    # The install script downloads zstd-compressed archives.
    have curl || package_install curl
    have zstd || package_install zstd
    if [ -n "${SETUP_DRY_RUN:-}" ]; then
        run sh "< https://ollama.com/install.sh"
    else
        curl -fsSL https://ollama.com/install.sh | sh
    fi
fi
