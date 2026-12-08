#!/usr/bin/env bash
# qa-canon shared gate library. macOS bash 3.2 safe. fail-closed helpers.
# source in any *_gate.sh:  . "$(dirname "$0")/lib/gate-lib.sh"
# Design rule: gate helpers NEVER fail-open. Missing file = error, not "0".
set -u

# korean-safe capture: utf-8 output must not crash the gate
qa_run() {            # qa_run cmd...  -> QA_OUT set, returns rc
  QA_OUT="$( "$@" 2>&1 )"; return $?
}

# grep count WITHOUT fail-open masking. missing file -> -1 + rc2 (do not treat as 0).
qa_count() {          # qa_count <ERE> <file> -> prints int
  local pat="$1" file="$2"
  [ -f "$file" ] || { echo "-1"; return 2; }
  grep -cE "$pat" "$file" 2>/dev/null   # no-match prints 0 (real 0); never add '|| echo 0'
  return 0
}

# empty-array guard helper for bash 3.2 + set -u
qa_arr_empty() { [ "$#" -eq 0 ]; }

# FIX contract (2026-11-26): a FAIL line says what broke; the FIX line right under it says what to run.
# Why (PM-20261121-01, 2026-11-21, haengseongjigi): a gate left only FAIL[web], so the cause was guessed twice.
# The third argument is optional, so gates written before this date keep working. Test: qa-canon/fix_hint.test.sh
qa_fail() {           # qa_fail <gate> <reason> [fix]
  QA_RC=1; QA_FAILED="${QA_FAILED:-} $1"; printf 'FAIL[%s]: %s\n' "$1" "$2" >&2
  [ -n "${3:-}" ] && printf 'FIX[%s]: %s\n' "$1" "$3" >&2
  return 0
}
qa_ok()   { printf 'PASS[%s]: %s\n' "$1" "$2"; }
# SKIP (2026-11-27): a check that could not measure says so. It is not a pass and not a fail; close.sh counts these lines.
# Use it only for an optional check whose tool or input is absent. A required input that is missing stays a qa_fail.
qa_skip() { printf 'SKIP[%s]: %s\n' "$1" "$2"; }           # qa_skip <gate> <what was not measured and why>

# --- helpers added 2026-11-29 (ideas from the Elanous source analysis). Test: qa-canon/helpers.test.sh ---
# Bounded child: a time limit and an output cap around one command. rc 142 = time limit, 141 = output cap.
# ponytail: the alarm stops the direct child only; a grandchild that ignores the closed pipe can live on. Use a process group if that happens.
qa_bounded() {        # qa_bounded <name> <seconds> <max-bytes> cmd...  -> rc of cmd
  local name="$1" secs="$2" max="$3" rc; shift 3
  command -v perl >/dev/null 2>&1 || { qa_skip "$name" "perl 없음 — 시간 제한을 걸지 못했다"; "$@"; return $?; }
  # The command runs in its own process group, so a stop also ends the processes it started (2026-11-29: a cut gate left node --test running).
  # ponytail: a process that leaves the group (setsid, nohup daemon) survives; the group has no terminal, so do not use this for interactive commands.
  perl -e 'my $t=shift; my $p=fork; defined $p or exit 127; if(!$p){setpgrp(0,0); exec @ARGV or exit 127} setpgrp($p,$p);
    my $stop=sub{kill "TERM",-$p; select(undef,undef,undef,0.5); kill "KILL",-$p};
    $SIG{ALRM}=sub{$stop->(); exit 142}; $SIG{TERM}=$SIG{INT}=$SIG{HUP}=sub{$stop->(); exit 143};
    alarm $t; waitpid $p,0; my $s=$?; $stop->() if $s&127; exit(($s&127)?128+($s&127):$s>>8)' "$secs" "$@" 2>&1 | head -c "$max"; rc=${PIPESTATUS[0]}
  [ "$rc" -eq 142 ] && qa_fail "$name" "${secs}초 제한 초과" "느린 원인을 고친다. 정말 오래 걸리는 검사라면 QA_GATE_TIMEOUT=<초> 로 제한을 늘려 다시 실행한다"
  [ "$rc" -eq 141 ] && qa_fail "$name" "출력이 ${max}바이트 상한을 넘었다" "게이트 출력을 줄인다. 필요하면 QA_GATE_MAX_BYTES=<바이트> 로 상한을 늘린다"
  return "$rc"
}

# Lock directory with an owner file (pid + process start time), for a ledger that several sessions write.
# ponytail: no waiting and no TTL; the caller retries. A lock whose owner file is still empty is treated as stale.
qa_proc_start() { ps -o lstart= -p "$1" 2>/dev/null | sed 's/^ *//; s/ *$//'; }
qa_lock() {           # qa_lock <lock-dir> -> 0 taken / 1 a live owner holds it
  local d="$1" pid="" start=""
  if ! mkdir "$d" 2>/dev/null; then
    [ -f "$d/owner" ] && read -r pid start < "$d/owner"
    if [ -n "$pid" ] && kill -0 "$pid" 2>/dev/null && [ "$(qa_proc_start "$pid")" = "$start" ]; then return 1; fi
    rm -f "$d/owner"; rmdir "$d" 2>/dev/null; mkdir "$d" 2>/dev/null || return 1   # dead owner or reused pid
  fi
  printf '%s %s\n' "$$" "$(qa_proc_start $$)" > "$d/owner"
}
qa_unlock() {         # qa_unlock <lock-dir> -> 0 released / 1 not the owner (left as it is)
  local d="$1" pid="" start=""
  [ -f "$d/owner" ] && read -r pid start < "$d/owner"
  [ "$pid" = "$$" ] && [ "$start" = "$(qa_proc_start $$)" ] || return 1
  rm -f "$d/owner"; rmdir "$d"
}

# Guarded delete: only a real directory (no symlink) directly under the allowed parent.
qa_safe_rm() {        # qa_safe_rm <dir> <allowed-parent>
  local d="${1:-}" parent="${2:-}"
  if [ -n "$d" ] && [ -n "$parent" ] && [ -d "$d" ] && [ ! -L "$d" ] && [ -d "$parent" ] \
     && [ "$(cd "$(dirname "$d")" && pwd -P)" = "$(cd "$parent" && pwd -P)" ]; then rm -rf "$d"; return $?; fi
  qa_fail safe_rm "지우지 않았다: '$d' 는 '$parent' 바로 아래의 실제 폴더가 아니다" "경로를 확인한다. 심볼릭 링크와 상위 폴더 밖의 경로는 지우지 않는다"
  return 1
}

# PATH repair for hooks, cron and launchd: add a standard bin directory only when it is missing.
qa_path_fix() {
  local d
  for d in /opt/homebrew/bin /usr/local/bin /usr/bin /bin "$HOME/.local/bin"; do
    [ -d "$d" ] || continue
    case ":$PATH:" in *":$d:"*) ;; *) PATH="$PATH:$d";; esac
  done
  export PATH
}

# Armed file: risky automation runs only when the file exists. No file means off. Tests must use their own path.
qa_armed() {          # qa_armed <name> <armed-file> -> 0 armed / 1 off
  [ -f "${2:-}" ] && return 0
  qa_fail "$1" "무장 파일 없음 (${2:-}) — 꺼진 상태로 본다" "의도한 실행이면 사용자 승인 후 touch \"${2:-}\" 하고 다시 실행한다"
  return 1
}

# Shape check before a write: the front matter (between the first two --- lines) must hold each key with a value.
qa_shape() {          # qa_shape <name> <file> <key>...
  local name="$1" f="$2" k bad=0 fm; shift 2
  [ -f "$f" ] || { qa_fail "$name" "파일 없음: $f" "쓰기 전에 원본 파일 경로를 확인한다"; return 1; }
  fm="$(awk 'NR==1 && $0!="---" {exit} NR>1 && $0=="---" {exit} NR>1 {print}' "$f")"
  for k in "$@"; do
    printf '%s\n' "$fm" | grep -qE "^$k:[[:space:]]*[^[:space:]]" && continue
    qa_fail "$name" "$f: 머리말에 '$k' 가 없거나 값이 비었다" "$f 첫머리의 --- 줄 사이에 '$k: <값>' 줄을 넣는다"; bad=1
  done
  return "$bad"
}

# Download with consent and a pinned SHA-256. Nothing is fetched without QA_INSTALL_YES=1; nothing is kept on a mismatch.
qa_fetch_verified() { # qa_fetch_verified <name> <url> <sha256> <out-file>
  local name="$1" url="$2" want="$3" out="$4" got
  [ "${QA_INSTALL_YES:-}" = 1 ] || { qa_fail "$name" "동의 표시 없음 — 받지 않았다 ($url)" "출처와 라이선스를 확인하고, 사용자 승인 후 QA_INSTALL_YES=1 을 붙여 다시 실행한다"; return 1; }
  printf '%s' "$want" | grep -qE '^[0-9a-f]{64}$' || { qa_fail "$name" "고정 SHA-256 값이 64자리 16진수가 아니다" "공식 배포처의 체크섬을 그대로 넣는다"; return 1; }
  curl -fsSL "$url" -o "$out.part" || { rm -f "$out.part"; qa_fail "$name" "내려받기 실패: $url" "주소와 네트워크를 확인한다"; return 1; }
  got="$(shasum -a 256 "$out.part" | cut -d' ' -f1)"
  [ "$got" = "$want" ] || { rm -f "$out.part"; qa_fail "$name" "체크섬 불일치: 기대 ${want:0:12} 실제 ${got:0:12} — 파일을 남기지 않았다" "공식 체크섬과 주소를 다시 확인한다. 값이 맞는데도 다르면 설치를 멈추고 사용자에게 알린다"; return 1; }
  mv "$out.part" "$out"
}
