#!/usr/bin/env bash
# Run setup scripts from setup/, in the order they depend on each other.
#
#     bash setup.sh base embedded rust    # runs rust, base, embedded
#     bash setup.sh all                   # everything this platform supports
#     bash setup.sh --dry-run all         # only print what would run (or -n)
#     bash setup.sh --update all          # upgrade what's installed
#     bash setup.sh --remove lean nix     # remove what these scripts installed
#
# Stops at the first script that fails. Under `all`, scripts that don't
# support this platform are skipped with a warning instead.
#
# --update installs nothing new: it upgrades system packages, then each script
# updates its tools if they are there. --remove runs the scripts in reverse
# order (rust last, since removing it takes every cargo tool with it), leaves
# system packages alone, and doesn't take `all`.

. "$(dirname "$0")/setup/lib.sh"

# Every script, in the order they run: brew first, because on macOS the
# others install packages with it. Then rust, because other scripts
# build tools with cargo, and android and embedded need Rust.
order=(brew rust base tailscale devel nix lean writing gtk embedded android ollama claude)

usage() {
    printf 'usage: bash setup.sh [-n|--dry-run] [--update|--remove] all | SCRIPT...\n' >&2
    printf 'scripts: %s\n' "${order[*]}" >&2
    exit 1
}

[ "$#" -gt 0 ] || usage

selected=" "
for arg in "$@"; do
    case "$arg" in
        all) export SETUP_ALL=1 ;;
        -n|--dry-run) export SETUP_DRY_RUN=1 ;;
        --update) export SETUP_UPDATE=1 ;;
        --remove) export SETUP_REMOVE=1 ;;
        -h|--help) usage ;;
        *)
            case " ${order[*]} " in
                *" $arg "*) selected="$selected$arg " ;;
                *) printf '\033[1;31merror:\033[0m unknown script: %s\n' "$arg" >&2; usage ;;
            esac
            ;;
    esac
done

# Flags alone, like `--dry-run`, name nothing to run.
[ -n "${SETUP_ALL:-}" ] || [ "$selected" != " " ] || usage

if updating && removing; then
    die "--update and --remove don't go together"
fi
if removing && [ -n "${SETUP_ALL:-}" ]; then
    die "--remove doesn't take all: name the scripts to remove"
fi

if updating; then
    system_upgrade
fi
if removing; then
    reversed=()
    for name in "${order[@]}"; do
        reversed=("$name" ${reversed[@]+"${reversed[@]}"})
    done
    order=("${reversed[@]}")
fi

for name in "${order[@]}"; do
    if [ -z "${SETUP_ALL:-}" ]; then
        case "$selected" in
            *" $name "*) ;;
            *) continue ;;
        esac
    fi

    log "setup/$name.sh"
    bash "$(dirname "$0")/setup/$name.sh" || die "setup/$name.sh failed"
done
