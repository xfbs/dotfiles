#!/usr/bin/env bash
# Status line: context bar (tokens), API-equivalent cost, sandbox state.
input=$(cat)

read -r used size cost < <(echo "$input" | jq -r '[
  (.context_window.total_input_tokens // 0),
  (.context_window.context_window_size // 0),
  (.cost.total_cost_usd // "-")
] | @tsv')

fmt_tokens() {
  awk -v n="$1" 'BEGIN {
    if (n >= 1000000) printf "%.1fM", n/1000000;
    else if (n >= 1000) printf "%.1fk", n/1000;
    else printf "%d", n }'
}

# Progress bar, 20 cells wide.
width=20
if [ "${size:-0}" -gt 0 ]; then
  pct=$(( used * 100 / size ))
else
  pct=0
fi
[ "$pct" -gt 100 ] && pct=100
filled=$(( pct * width / 100 ))
bar=""
for ((i = 0; i < width; i++)); do
  if [ "$i" -lt "$filled" ]; then bar+="█"; else bar+="░"; fi
done

if [ "$pct" -ge 80 ]; then color=31      # red
elif [ "$pct" -ge 50 ]; then color=33    # yellow
else color=32; fi                        # green

printf '\033[%sm%s\033[0m %s/%s (%s%%)' \
  "$color" "$bar" "$(fmt_tokens "$used")" "$(fmt_tokens "$size")" "$pct"

# Cost
if [ "$cost" != "-" ]; then
  printf ' | \033[36m$%.2f\033[0m' "$cost"
else
  printf ' | \033[36m$--\033[0m'
fi

# Sandbox (~/.local/bin/sandbox sets SANDBOX=1)
if [ "${SANDBOX:-}" = 1 ]; then
  printf ' | \033[32msandboxed\033[0m'
else
  printf ' | \033[31mnot sandboxed\033[0m'
fi
printf '\n'
