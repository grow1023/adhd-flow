#!/usr/bin/env bash
# qa-canon MASTER gate (template -> verify_<name>.sh). adhd-vibe
# OR-aggregate, fail-closed, macOS bash 3.2 safe. Exit 0 PASS / 1 FAIL.
# Loop contract: emits machine-readable FAIL[<gate>]: <reason> lines so an agent
# can diagnose -> fix -> re-run until exit 0 (this script is the JUDGE, not the fixer).
# Each FAIL[<gate>] line is followed by FIX[<gate>]: <what to run> (contract test: qa-canon/fix_hint.test.sh).
set -u

ROOT="${1:-$(pwd)}"; case "$ROOT" in --*) ROOT="$(pwd)";; esac
GATES_DIR="$(cd "$(dirname "$0")" && pwd)"
RC=0; FAILED=""
# shellcheck source=/dev/null
[ -f "$GATES_DIR/lib/gate-lib.sh" ] && . "$GATES_DIR/lib/gate-lib.sh"   # qa_bounded (2026-11-29). An old lib without it falls back below.
log()  { printf '%s\n' "$*"; }
fail() { RC=1; FAILED="$FAILED $1"; log "FAIL[$1]: $2"; [ -n "${3:-}" ] && log "FIX[$1]: $3"; return 0; }   # fail <gate> <reason> [fix]

# --- structure: loop-engineering requires SSoT + memory + readme ---
for f in REQUIREMENTS.md FAILURE_LOG.md README.md; do
  [ -f "$ROOT/$f" ] || fail structure "missing $f" "bash \"\$HOME/.claude/qa-canon/scaffold-qa.sh\" \"$ROOT\" adhd-vibe   (REQUIREMENTS·FAILURE_LOG·README 중 없는 것만 만든다)"
done

# --- run every *_gate.sh in gates/ (each HARD). fail-closed even on crash. ---
shopt -s nullglob 2>/dev/null || true
for g in "$GATES_DIR"/*_gate.sh; do
  [ -e "$g" ] || continue
  base="$(basename "$g")"
  if type qa_bounded >/dev/null 2>&1; then   # time limit + output cap per sub-gate; a hung gate fails instead of blocking
    qa_bounded "$base" "${QA_GATE_TIMEOUT:-600}" "${QA_GATE_MAX_BYTES:-1000000}" bash "$g" "$ROOT" "$@"; rc=$?
  else bash "$g" "$ROOT" "$@"; rc=$?; fi
  [ "$rc" -ne 0 ] && fail "$base" "exit $rc" "위의 FIX 줄을 적용한 뒤 이 게이트만 다시 실행: bash \"$g\" \"$ROOT\""
done

if [ "$RC" -eq 0 ]; then
  log "VERIFY PASS (root=$ROOT)"
else
  log "VERIFY FAIL:$FAILED"
fi
exit "$RC"
