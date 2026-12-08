# adhd-vibe

**Diagram-first answers for people with ADHD who code with an AI agent.**

[한국어](README.ko.md)

adhd-vibe is a Claude Code skill. It changes the shape of the agent's answers: a "you are here" map first, the next action first, side ideas parked for later, and every time estimate labeled. It adapts the rules of [i-have-adhd](https://github.com/ayghri/i-have-adhd) (MIT) and adds a diagram layer.

ADHD is not treated as a defect here. The skill shapes output for a reader who thinks well in pictures and forgets what is not on the screen.

## What an answer looks like

A request in the middle of a five-step database migration gets this shape:

```mermaid
flowchart LR
  S1["1 ✓"] --> S2["2 Schema change ✓"] --> S3["3 Backfill (now)"] --> S4["4"] --> S5["5"]
```

Then a short numbered list for the current step, and one last line:

> Next: run query 1 and count the rows that need a value.

When nothing is open, the skill stays quiet. "What is 17 times 6?" gets "102", with no diagram and no invented task.

## Install

As a Claude Code plugin:

```bash
claude plugin marketplace add grow1023/adhd-vibe
claude plugin install adhd-vibe@adhd-vibe
```

Then type `/adhd-vibe:adhd-vibe` in a session.

Or copy the skill folder by hand:

```bash
git clone https://github.com/grow1023/adhd-vibe
cp -R adhd-vibe/skills/adhd-vibe ~/.claude/skills/
```

Then type `/adhd-vibe`. Say "stop adhd mode" to turn it off.

## The rules

```mermaid
mindmap
  root((adhd-vibe))
    See it
      Diagram first
      You are here map
      Results marked ✓
    Start it
      Next action first
      One Next line at the end
    Stay on it
      Side ideas parked as later
      Five items per group
    Trust it
      Time numbers labeled
      Causes need evidence
      Host rules win
```

1. Put the answer or the next action first.
2. Show one Mermaid diagram when the answer has steps, a decision, a state, a structure, or numbers. Use 12 nodes or fewer, no styling.
3. Select the diagram type from the content: flowchart, xychart, quadrant, gantt, mindmap, or sequence.
4. In multi-step work, show the map in each turn, with ✓ on done steps and "now" on the current step.
5. Number the steps. Show five items or fewer per group.
6. Park side ideas on a "later" list. Do not act on them now.
7. Give a time number only with a measurement or an estimate label.
8. Name a cause only when the evidence shows it. Otherwise list guesses, each with one check.
9. Show what works now, with one place to see it.
10. No preamble, no recap, no closing phrase.
11. End open work with one "Next:" line. Do not invent one when nothing is open.

The full text is in [skills/adhd-vibe/SKILL.md](skills/adhd-vibe/SKILL.md). It is written in ASD-STE100-style plain English so that models read it one way.

## Differences from i-have-adhd

| | i-have-adhd 0.5.0 | adhd-vibe 0.1.0 |
|---|---|---|
| Diagrams | Not mentioned | First tool for structure, with a "you are here" map |
| Time estimates | "Give specific time estimates" | Only measured or labeled as an estimate |
| Error causes | "State cause and fix" | Cause only with evidence, else ranked guesses |
| Next action | Always end with one | Only when work is open |
| Host rules | Harness outranks the skill | Same, and required closing sections stay |
| Side ideas | Offer as a separate question | Park on a "later" list |

## Evaluation

[evals/](evals/) has 10 Korean prompts and a checker (`evals/check.py`, standard library only). The checker tests what the rules promise: a diagram where structure exists, no diagram in a one-line reply, a "now" mark in progress updates, a "Next:" line only for open work, labeled time numbers, and diagram limits.

One run per prompt with `claude-opus-5-5` in Claude Code 2.1.339:

| Condition | Passed |
|---|---|
| No skill | 0 of 6 |
| i-have-adhd 0.5.0 | 1 of 6 |
| adhd-vibe 0.1.0 | 10 of 10 |

These numbers show that the checks tell the conditions apart. They do not measure answer quality, and the checker encodes adhd-vibe's own rules. Details and limits are in [evals/RESULTS.md](evals/RESULTS.md).

## Limits

- Mermaid needs a renderer. GitHub and many chat clients draw it. Some terminals show the raw text. The skill then falls back to a text map such as `Install ✓ → Compare ✓ → Build (now) → Test`.
- The test setup had its own writing rules. Results in other setups can differ.
- One run per prompt is a smoke test, not a statistical result.
- This is an output style. It does not diagnose ADHD and it is not medical advice.

## Development

```bash
bash gates/verify_adhd-vibe.sh .      # every structural check, exit 0 = pass
python3 evals/check.py --selftest     # checker self-test
python3 evals/check.py responses.jsonl
```

## Credits

Rules adapted from [i-have-adhd](https://github.com/ayghri/i-have-adhd) by Ayoub Ghriss (MIT). Thanks to that project for the base rules and the evaluation idea.

## License

[MIT](LICENSE). The upstream copyright notice is kept.
