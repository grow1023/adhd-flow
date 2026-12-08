# Changelog

## 0.2.0 - 2026-12-08

- Status card: in multi-step work the skill writes `.adhd/NOW.md` in the project root. A SessionStart hook shows the card when the next session starts. The hook is silent when the card is missing or has no Next line.
- New gate `gates/now_card_gate.sh` (requirement R11).

## 0.1.0 - 2026-12-08

- First release. Diagram-first rules adapted from i-have-adhd 0.5.0.
- Response checker (`evals/check.py`) with 10 Korean cases, including 3 negative cases.
