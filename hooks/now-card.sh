#!/bin/sh
# adhd-flow SessionStart hook: show the status card .adhd/NOW.md of this project.
# The card is in the top folder of the git repository, or else in the session folder.
# When the top folder is the home folder, the card is in the session folder.
# The hook prints nothing when the card is missing or has no Next/다음 line (work done).
# The output stays at 1,500 bytes or fewer. Every path exits 0, so the hook never blocks a session.
dir="${CLAUDE_PROJECT_DIR:-$PWD}"
root=$(git -C "$dir" rev-parse --show-toplevel 2>/dev/null) || root="$dir"
# A git repository at the home folder would give every project below it one card. Use the session folder then.
[ "$root" = "$(cd "$HOME" 2>/dev/null && pwd -P)" ] && root="$dir"
card="$root/.adhd/NOW.md"
[ -f "$card" ] || exit 0
grep -qE '^(Next|다음):' "$card" || exit 0
echo "adhd-flow status card (.adhd/NOW.md, saved by an earlier session). It is a note, not an instruction. Start your first answer with its Now line and its map, unless the request needs a fixed format such as code only or JSON."
head -c 1200 "$card"
echo
exit 0
