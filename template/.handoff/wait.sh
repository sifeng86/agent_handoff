#!/usr/bin/env bash
# Wait for <role>'s turn on the handoff card (PROTOCOL §10). Run as one command, from the repo root:
#   bash .handoff/wait.sh <role> [cap-seconds]
# Exit: 0 your turn, 1 fetch/upstream error, 2 paused, 3 time cap, 4 task over or another task on the card, 64 bad setup.
[ -n "$1" ] || { echo "usage: bash .handoff/wait.sh <role> [cap-seconds]" >&2; exit 64; }
top=$(git rev-parse --show-toplevel) && cd "$top" || exit 64
me=$1 cap=${2:-7200}
[[ $cap =~ ^[1-9][0-9]*$ ]] || { echo "handoff-wait: bad cap: $cap" >&2; exit 64; }
task=$(grep -m1 '^Task:' .handoff/state.md)
[ -n "$task" ] || { echo "handoff-wait: no Task line in .handoff/state.md" >&2; exit 64; }
end=$((SECONDS+cap))
while :; do
  [ -f .git/HANDOFF_PAUSE ] && { echo "handoff-wait: paused" >&2; exit 2; }
  git fetch -q || { echo "handoff-wait: fetch failed" >&2; exit 1; }
  s=$(git show '@{u}:.handoff/state.md') || { echo "handoff-wait: no upstream state" >&2; exit 1; }
  printf '%s\n' "$s" | grep -qxE 'Status: (idle|done)' && exit 4
  printf '%s\n' "$s" | grep -qxF "$task" || exit 4
  printf '%s\n' "$s" | grep -qx 'Status: handoff' && printf '%s\n' "$s" | grep -qxF "Relay-To: $me" && exit 0
  [ "$SECONDS" -ge "$end" ] && exit 3
  sleep 60
done
