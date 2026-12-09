#!/usr/bin/env bash
# Pull this repo and its submodules, then update the machine.

# Braces: bash reads the whole block before the pull can change this file.
{
    set -euo pipefail
    cd "$(dirname "$0")"
    git pull --rebase --autostash
    git submodule update --init --recursive
    exec bash setup.sh --update "${@:-all}"
}
