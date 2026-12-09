#!/usr/bin/env bash
# Ollama, for running language models locally.
#
# On Linux, from ollama's own install script: distribution packages lag far
# behind, and new models often need a recent ollama. The script installs into
# /usr/local, creates an `ollama` system user, and sets up and starts a systemd
# service. With an AMD GPU it also downloads the ROCm bundle; with an NVIDIA
# GPU it adds NVIDIA's repository and installs CUDA drivers.
#
# It only runs when ollama isn't installed: updating means downloading
# everything again, so do that by hand (see the hint below).

. "$(dirname "$0")/lib.sh"

case "$OS" in
    macos|freebsd)
        package_install ollama
        exit 0
        ;;
esac

# Fedora's own packages would leave a second binary and service around.
if [ "$OS" = fedora ] && rpm -q ollama-base >/dev/null 2>&1; then
    log "removing Fedora's ollama packages"
    as_root dnf remove -y 'ollama*'
fi

if [ -x /usr/local/bin/ollama ]; then
    log "ollama is already installed"
    hint "to update it: curl -fsSL https://ollama.com/install.sh | sh"
else
    log "installing ollama"
    if [ -n "${SETUP_DRY_RUN:-}" ]; then
        run sh "< https://ollama.com/install.sh"
    else
        curl -fsSL https://ollama.com/install.sh | sh
    fi
fi
