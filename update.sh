#!/usr/bin/env bash
# Pull this repo and its submodules, then update the machine.
{
    set -euo pipefail
    cd "$(dirname "$0")"
    git pull --rebase --autostash
    git submodule update --init --recursive
    exec bash setup.sh --update "${@:-all}"
}
