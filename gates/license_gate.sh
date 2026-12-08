#!/usr/bin/env bash
# license_gate — HARD. LICENSE keeps the upstream MIT notice and names this project. SKILL.md credits upstream.
set -u
ROOT="${1:-$(pwd)}"; case "$ROOT" in --*) ROOT="$(pwd)";; esac
RC=0
fail(){ RC=1; printf 'FAIL[license]: %s\n' "$1" >&2; printf 'FIX[license]: %s\n' "$2" >&2; return 0; }
L="$ROOT/LICENSE"
[ -f "$L" ] || { fail "LICENSE missing" "restore LICENSE from git"; exit 1; }
grep -q '^MIT License' "$L" || fail "LICENSE is not MIT" "keep the MIT License text"
grep -q 'Copyright (c) 2026 Ayoub Ghriss' "$L" || fail "upstream copyright notice missing" "keep the line 'Copyright (c) 2026 Ayoub Ghriss'"
grep -q 'Copyright (c) 2026 grow1023' "$L" || fail "project copyright line missing" "add 'Copyright (c) 2026 grow1023'"
grep -q 'Ayoub Ghriss' "$ROOT/skills/adhd-vibe/SKILL.md" || fail "SKILL.md does not credit upstream" "keep the Credit section in SKILL.md"
exit $RC
