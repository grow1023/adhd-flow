# adhd-flow — Requirements (SSoT)

> Each row maps to a check. The master gate runs every `gates/*_gate.sh`.

| id | requirement | gate |
|---|---|---|
| R1 | SKILL.md has the frontmatter, the off switch, and every rule section | skill_gate.sh |
| R2 | Plugin and marketplace manifests are valid and match VERSION | plugin_gate.sh |
| R3 | LICENSE keeps the upstream MIT notice and names this project | license_gate.sh |
| R4 | The response checker passes its self-test, and the case set has positive, negative and "now" cases | evals_gate.sh |
| R5 | The repository has no secrets | secrets_gate.sh |
| R6 | The repository has no local machine paths or personal mail addresses | privacy_gate.sh |
| R7 | Required files exist | count_gate.sh |
| R8 | Every requirement row maps to a real check | req_coverage_gate.sh |
| R9 | No vertical stripe styles in any shipped page | no_vertical_stripe_gate.sh |
| R10 | Real responses pass evals/check.py (paid model calls, so a person runs it and records RESULTS.md) | human |
| R11 | The SessionStart hook shows `.adhd/NOW.md` from the project root, stays silent without a card or a Next line, and prints 1,500 bytes or fewer | now_card_gate.sh |
