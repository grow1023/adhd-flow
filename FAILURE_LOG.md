# adhd-flow — Failure Log

| date | id | symptom | root cause | fix | check added |
|---|---|---|---|---|---|
| 2026-12-08 | F1 | A one-line fact and a thank-you reply got an invented "Next:" task | Rule 11 had no "open work" condition | Rule 11 applies only to open work | check.py: `"next": "forbidden"` on negative cases |
| 2026-12-08 | F3 | The checker missed Korean time numbers such as "10분이" and "5~10분쯤" | The pattern ended in `\b`, and Hangul counts as a word character | English units keep `\b`; Korean units need none | check.py self-test: 3 Korean time cases |
| 2026-12-08 | F2 | After the F1 fix, the teaching answer lost its "Next:" line | Teaching answers were not classed as open work | A teaching answer ends with one small action to try | case `explain` keeps `"next": true` |
