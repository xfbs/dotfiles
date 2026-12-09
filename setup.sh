#!/usr/bin/env bash
# Run setup scripts from setup/, in the order they depend on each other.
#
#     bash setup.sh base embedded rust    # runs rust, base, embedded
#     bash setup.sh all                   # everything this platform supports
#     bash setup.sh --dry-run all         # only print what would run (or -n)
#
# Stops at the first script that fails. Under `all`, scripts that don't
# support this platform are skipped with a warning instead.

. "$(dirname "$0")/setup/lib.sh"

# Every script, in the order they run: rust first, because other scripts
# build tools with cargo, and android and embedded need Rust.
order=(rust base devel nix lean writing gtk embedded android ollama claude)

usage() {
    printf 'usage: bash setup.sh [-n|--dry-run] all | SCRIPT...\n' >&2
    printf 'scripts: %s\n' "${order[*]}" >&2
    exit 1
}

[ "$#" -gt 0 ] || usage

selected=" "
for arg in "$@"; do
    case "$arg" in
        all) export SETUP_ALL=1 ;;
        -n|--dry-run) export SETUP_DRY_RUN=1 ;;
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
