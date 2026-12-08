# Results

| | |
|---|---|
| Date | 2026-12-08 |
| Model | `claude-opus-5-5` |
| Runner | Claude Code 2.1.339, headless (`claude -p`), tools, hooks and MCP servers off |
| Runs | One run per case |
| Name | The tests ran under the working name "adhd-vibe". Only the name changed after the tests. |
| Setup | A personal Claude Code setup with its own Korean writing rules, including a preference for charts. The setup is not part of this repository. |

## Pass counts

| Condition | Cases | Passed | Failures |
|---|---|---|---|
| No skill | 6 | 0 | 6 × no "Next:" line, 1 × no diagram |
| i-have-adhd 0.5.0 (always-on text) | 6 | 1 | 3 × no diagram, 3 × unlabeled time number, 1 × no "Next:" line |
| adhd-flow 0.1.0 | 10 | 10 | none |

The first two conditions ran only the first six cases. Those six cases existed before the skill. The last four cases (`progress` and three negative cases) were added for adhd-flow.

The checker encodes adhd-flow's own promises. So the table shows that the checks tell the conditions apart. It does not show that adhd-flow answers are better.

## How the rules changed during the run

| Version | Change | Result |
|---|---|---|
| v1 | First text | 10 of 10 under the first checker. A stricter checker then found 2 failures: a one-line fact and a thank-you reply got an invented "Next:" task. |
| v2 | Rule 11 applies only to open work | The negative cases passed. The teaching answer (`explain`) lost its "Next:" line. |
| v3 (0.1.0) | A teaching answer counts as open work | `explain`, `direct-answer` and `casual` ran again and passed. |

The final 10 of 10 combines 7 answers from the v2 text and 3 answers from the v3 text. v2 and v3 differ by one paragraph in rule 11.

## Other observations

- All 7 positive cases had exactly one diagram. The three negative cases had none.
- On the six shared cases, adhd-flow answers were 12,827 characters in total. Without the skill they were 14,923 characters.
- In 2 of the 10 final calls the runner also called an advisor model. This affects cost, not the checks.
- One extra run went through the installed plugin (`/adhd-flow <prompt>` for the `progress` case) instead of an appended system prompt. It passed.
- After publication, a bug in the checker came to light: a time number followed directly by Hangul ("10분이") was not matched. The fix changed no adhd-flow result. It added one more failure to the i-have-adhd row.

## Limits

- One run per case. Differences between single runs can be chance.
- The checks are regular expressions. A person read the answers. No model graded them.
- The diagrams in the 7 positive answers and in both READMEs were rendered with Mermaid 11.17.2 in headless Chrome. All rendered without a syntax error.
- The test setup already preferred charts. Other setups can show a larger or smaller change.
