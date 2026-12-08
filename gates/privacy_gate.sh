#!/usr/bin/env bash
# privacy_gate — HARD. No local machine paths or personal mail addresses in tracked text.
set -u
ROOT="${1:-$(pwd)}"; case "$ROOT" in --*) ROOT="$(pwd)";; esac
hits=$(grep -rInE '/Users/[A-Za-z]|/Volumes/[A-Za-z]|/home/[a-z]+/|[A-Za-z0-9._%+-]+@(gmail|naver|daum|kakao|outlook|hotmail|yahoo|icloud)\.' "$ROOT" --exclude-dir=.git --exclude=privacy_gate.sh 2>/dev/null)
if [ -n "$hits" ]; then
  printf 'FAIL[privacy]: local path or personal address found:\n%s\n' "$hits" >&2
  printf 'FIX[privacy]: replace the path with a repository-relative path and remove the address\n' >&2
  exit 1
fi
exit 0
