#!/usr/bin/env bash
# skill_gate — HARD. SKILL.md has the frontmatter, the off switch, and every rule section.
set -u
ROOT="${1:-$(pwd)}"; case "$ROOT" in --*) ROOT="$(pwd)";; esac
F="$ROOT/skills/adhd-flow/SKILL.md"; RC=0
fail(){ RC=1; printf 'FAIL[skill]: %s\n' "$1" >&2; printf 'FIX[skill]: %s\n' "$2" >&2; return 0; }
[ -f "$F" ] || { fail "missing skills/adhd-flow/SKILL.md" "git checkout -- skills/adhd-flow/SKILL.md"; exit 1; }
[ "$(head -1 "$F")" = "---" ] || fail "no frontmatter" "start SKILL.md with a --- frontmatter block"
grep -q '^name: adhd-flow$' "$F" || fail "frontmatter name is not adhd-flow" "set 'name: adhd-flow' in the frontmatter"
grep -q '^description: ' "$F" || fail "no description" "add a 'description:' line to the frontmatter"
grep -q '^disable-model-invocation: true$' "$F" || fail "model invocation is not disabled" "add 'disable-model-invocation: true'"
grep -q 'stop adhd mode' "$F" || fail "no off switch" "add the 'stop adhd mode' sentence to Persistence"
for h in '## Persistence' '### 2. Show a diagram' '### 4. Show "you are here"' '### 6. Park side ideas' '### 7. Label every time estimate' '### 8. Report errors with evidence' '### 11. End open work' '## Status card' '## Host rules win' '## Fallback when Mermaid does not render' '## Credit'; do
  grep -qF -- "$h" "$F" || fail "missing section: $h" "restore the section '$h' in SKILL.md"
done
exit $RC
