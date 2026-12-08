#!/usr/bin/env bash
# evals_gate — HARD. The response checker passes its self-test. The case set has positive and negative cases.
set -u
ROOT="${1:-$(pwd)}"; case "$ROOT" in --*) ROOT="$(pwd)";; esac
RC=0
fail(){ RC=1; printf 'FAIL[evals]: %s\n' "$1" >&2; printf 'FIX[evals]: %s\n' "$2" >&2; return 0; }
python3 -I "$ROOT/evals/check.py" --selftest >/dev/null 2>&1 || fail "check.py self-test failed" "python3 -I evals/check.py --selftest"
n=$(grep -c '"id"' "$ROOT/evals/cases.jsonl" 2>/dev/null); n=${n:-0}
[ "$n" -ge 10 ] || fail "cases.jsonl has $n cases (need 10 or more)" "add cases to evals/cases.jsonl"
neg=$(grep -cE '"chart": ?"forbidden"' "$ROOT/evals/cases.jsonl" 2>/dev/null); neg=${neg:-0}
[ "$neg" -ge 3 ] || fail "only $neg negative cases (need 3 or more)" "add cases with \"chart\": \"forbidden\""
grep -qE '"now": ?true' "$ROOT/evals/cases.jsonl" || fail "no case checks the 'now' mark" "add a multi-step progress case with \"now\": true"
exit $RC
