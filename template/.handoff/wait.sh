#!/usr/bin/env bash
# Wait on the upstream active card; in board mode, exit checks use your home card (PROTOCOL §10–11).
# Run as one command, from the repo root:
#   bash .handoff/wait.sh <role> [cap-seconds]
# Exit: 0 your turn, 1 fetch/upstream error, 2 paused, 3 time cap, 4 home task over/changed or group gone, 64 bad setup.
[ -n "$1" ] || { echo "usage: bash .handoff/wait.sh <role> [cap-seconds]" >&2; exit 64; }
top=$(git rev-parse --show-toplevel) && cd "$top" || exit 64
me=$1 cap=${2:-7200}
[[ $cap =~ ^[1-9][0-9]*$ ]] || { echo "handoff-wait: bad cap: $cap" >&2; exit 64; }
home=.handoff/state.md group=
has_group() {
  local line
  while IFS= read -r line; do [[ $line == "- $group:"* ]] && return 0; done
  return 1
}
if grep -q '^Active:' .handoff/state.md; then
  group=${me%%-*}
  [[ $me == *-* ]] && has_group < .handoff/state.md || { echo "handoff-wait: role needs a group on the board: $me" >&2; exit 64; }
  home=.handoff/cards/$group.md
fi
task=$(grep -m1 '^Task:' "$home")
[ -n "$task" ] || { echo "handoff-wait: no Task line in $home" >&2; exit 64; }
end=$((SECONDS+cap))
while :; do
  [ -f .git/HANDOFF_PAUSE ] && { echo "handoff-wait: paused" >&2; exit 2; }
  git fetch -q || { echo "handoff-wait: fetch failed" >&2; exit 1; }
  s=$(git show '@{u}:.handoff/state.md') || { echo "handoff-wait: no upstream state" >&2; exit 1; }
  h=$s
  if [ -n "$group" ]; then
    has_group <<< "$s" || exit 4
    h=$(git show "@{u}:$home" 2>/dev/null) || exit 4
  fi
  printf '%s\n' "$h" | grep -qxE 'Status: (idle|done)' && exit 4
  printf '%s\n' "$h" | grep -qxF "$task" || exit 4
  if [ -n "$group" ]; then
    active=$(printf '%s\n' "$s" | sed -n 's/^Active: *//p' | head -n 1)
    s=$(git show "@{u}:.handoff/cards/$active.md" 2>/dev/null) || { echo "handoff-wait: no upstream active card" >&2; exit 1; }
  fi
  printf '%s\n' "$s" | grep -qx 'Status: handoff' && printf '%s\n' "$s" | grep -qxF "Relay-To: $me" && exit 0
  [ "$SECONDS" -ge "$end" ] && exit 3
  sleep 60
done
