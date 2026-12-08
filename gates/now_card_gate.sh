#!/usr/bin/env bash
# now_card_gate — HARD. The SessionStart hook shows .adhd/NOW.md from the project root,
# stays silent without a card or a Next line, and prints 1,500 bytes or fewer.
set -u
ROOT="${1:-$(pwd)}"; case "$ROOT" in --*) ROOT="$(pwd)";; esac
HOOK="$ROOT/hooks/now-card.sh"; RC=0
fail(){ RC=1; printf 'FAIL[now_card]: %s\n' "$1" >&2; printf 'FIX[now_card]: %s\n' "$2" >&2; return 0; }
[ -f "$HOOK" ] || { fail "missing hooks/now-card.sh" "restore hooks/now-card.sh"; exit 1; }
python3 -I - "$ROOT/hooks/hooks.json" <<'PY' || fail "hooks.json does not run now-card.sh at SessionStart" "add a SessionStart command 'sh \"${CLAUDE_PLUGIN_ROOT}/hooks/now-card.sh\"' to hooks/hooks.json"
import json, sys
try:
    h = json.load(open(sys.argv[1], encoding="utf-8"))
    cmds = [c.get("command", "") for e in h["hooks"]["SessionStart"] for c in e["hooks"]]
except Exception:
    sys.exit(1)
sys.exit(0 if any("hooks/now-card.sh" in c for c in cmds) else 1)
PY
T=$(mktemp -d) || { fail "mktemp failed" "set TMPDIR to a writable folder"; exit 1; }
trap 'rm -rf "$T"' EXIT
run(){ CLAUDE_PROJECT_DIR="$1" sh "$HOOK"; }
card(){ mkdir -p "$1/.adhd"; printf '%s\n' "$2" > "$1/.adhd/NOW.md"; }

mkdir -p "$T/none"
out=$(run "$T/none"); rc=$?
{ [ "$rc" -eq 0 ] && [ -z "$out" ]; } || fail "no card: expected silent exit 0, got rc=$rc" "print nothing when .adhd/NOW.md is missing"

card "$T/open" "Now: Step B
Map: A ✓ → B (now)
Next: Run the test"
out=$(run "$T/open")
printf '%s' "$out" | grep -q '^Now: Step B$' || fail "open card: the Now line is not printed" "print the card when it has a Next line"

card "$T/done" "Now: Done
Map: A ✓ → B ✓"
out=$(run "$T/done")
[ -z "$out" ] || fail "finished card (no Next line): expected silence" "print nothing when the card has no Next or 다음 line"

big=$(python3 -I -c 'print("지금: 큰 카드\n다음: 확인\n" + "가" * 3000)')
card "$T/big" "$big"
n=$(run "$T/big" | wc -c | tr -d ' ')
{ [ "$n" -gt 0 ] && [ "$n" -le 1500 ]; } || fail "oversized card: printed $n bytes, limit 1500" "keep 'head -c' so the output stays at 1,500 bytes or fewer"

mkdir -p "$T/repo/sub"; git -C "$T/repo" init -q 2>/dev/null
card "$T/repo" "Now: Root card
Next: Look"
out=$(run "$T/repo/sub")
printf '%s' "$out" | grep -q '^Now: Root card$' || fail "session in a subfolder does not find the card at the git root" "resolve the root with git rev-parse --show-toplevel"
mkdir -p "$T/home/proj"; git -C "$T/home" init -q 2>/dev/null
H=$(cd "$T/home" && pwd -P)
card "$T/home" "Now: Home card
Next: Wrong"
card "$T/home/proj" "Now: Project card
Next: Right"
out=$(HOME="$H" CLAUDE_PROJECT_DIR="$H/proj" sh "$HOOK")
printf '%s' "$out" | grep -q '^Now: Project card$' || fail "git repository at HOME: the hook does not use the session folder card" "when the git top folder is HOME, use the session folder"
exit $RC
