# adhd-flow

**Diagram-first answers for people with ADHD who code with an AI agent.**

[한국어](README.ko.md)

![adhd-flow: a "you are here" map, then one Next line](assets/hero.png)

adhd-flow is a Claude Code skill. It changes the shape of the agent's answers: a "you are here" map first, the next action first, side ideas parked for later, and every time estimate labeled. It adapts the rules of [i-have-adhd](https://github.com/ayghri/i-have-adhd) (MIT) and adds a diagram layer.

ADHD is not treated as a defect here. The skill shapes output for a reader who thinks well in pictures and forgets what is not on the screen.

## What an answer looks like

A request in the middle of a five-step database migration gets this shape. The answer says "Step 3 of 5" and shows the map:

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
claude plugin marketplace add grow1023/adhd-flow
claude plugin install adhd-flow@adhd-flow
```

Then type `/adhd-flow` in a session. The full form `/adhd-flow:adhd-flow` also works.

Or copy the skill folder by hand:

```bash
git clone https://github.com/grow1023/adhd-flow
cp -R adhd-flow/skills/adhd-flow ~/.claude/skills/
```

Then type `/adhd-flow`. Say "stop adhd mode" to turn it off.

## Status card

With the plugin install, the skill keeps a status card at `.adhd/NOW.md` in the project root during multi-step work. The card has six lines or fewer: Now, Map, Step, Next, Later and Updated. When the next session starts, a SessionStart hook reads the card and gives it to the model. The first answer then starts with the current position.

- The hook prints nothing when the card is missing or the work is done (no Next line).
- The card is in the top folder of the git repository. If that folder is your home folder, the card is in the session folder.
- The hook adds 1,500 bytes or fewer to the context.
- The skill writes `.adhd/.gitignore` with `*`, so the card stays out of commits.
- A copied skill folder (the manual install) has no hook. The skill still writes the card, but nothing shows it at session start.
- A cloned repository can contain its own `.adhd/NOW.md`. The hook marks the card as a note, not an instruction. Read the card of a repository that you do not trust before you start a session in it.

## How it works

![How /adhd-flow shapes an answer](assets/architecture.png)

## The rules

```mermaid
mindmap
  root((adhd-flow))
    See
      Diagram first
      Map with now mark
    Start
      Next action first
    Stay
      Park side ideas
    Trust
      Labeled time numbers
      Causes need evidence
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

The full text is in [skills/adhd-flow/SKILL.md](skills/adhd-flow/SKILL.md). It is written in ASD-STE100-style plain English so that models read it one way.

## Differences from i-have-adhd

Quotes are rule headings from i-have-adhd `SKILL.md` at commit `a4335cf`.

| | i-have-adhd 0.5.0 | adhd-flow 0.1.0 |
|---|---|---|
| Diagrams | Not mentioned | First tool for structure, with a "you are here" map |
| Time estimates | "Give specific time estimates" | Only measured or labeled as an estimate |
| Error causes | "State cause and fix" | Cause only with evidence, else ranked guesses |
| Next action | Always end with one | Only when work is open |
| Host rules | Harness outranks the skill | Same, and required closing sections stay |
| Side ideas | Offer as a separate question | Park on a "later" list |

## Real test answers

Shortened answers from the test run below. The prompts were in Korean.

| Progress update | Error with thin evidence | Nothing open |
|---|---|---|
| ![Progress update](assets/gallery-1.png) | ![Error with thin evidence](assets/gallery-2.png) | ![Nothing open](assets/gallery-3.png) |

## Evaluation

[evals/](evals/) has 10 Korean prompts and a checker (`evals/check.py`, standard library only). The checker tests what the rules promise: a diagram where structure exists, no diagram in a one-line reply, a "now" mark in progress updates, a "Next:" line only for open work, labeled time numbers, and diagram limits.

One run per prompt with `claude-opus-5-5` in Claude Code 2.1.339:

| Condition | Passed |
|---|---|
| No skill | 0 of 6 |
| i-have-adhd 0.5.0 | 1 of 6 |
| adhd-flow 0.1.0 | 10 of 10 |

Of the 10 adhd-flow answers, 7 came from the previous rule text and 3 from the final text. The two texts differ by one paragraph. The tests ran under the working name "adhd-vibe".

These numbers show that the checks tell the conditions apart. They do not measure answer quality, and the checker encodes adhd-flow's own rules. Details and limits are in [evals/RESULTS.md](evals/RESULTS.md).

## Limits

- Mermaid needs a renderer. GitHub and many chat clients draw it. Some terminals show the raw text. The skill then falls back to a text map such as `Install ✓ → Compare ✓ → Build (now) → Test`.
- The test setup had its own writing rules. Results in other setups can differ.
- One run per prompt is a smoke test, not a statistical result.
- This is an output style. It does not diagnose ADHD and it is not medical advice.

## Development

```bash
bash gates/verify_adhd-flow.sh .      # every structural check, exit 0 = pass
python3 evals/check.py --selftest     # checker self-test
python3 evals/check.py responses.jsonl
```

## Credits

Rules adapted from [i-have-adhd](https://github.com/ayghri/i-have-adhd) by Ayoub Ghriss (MIT). Thanks to that project for the base rules and the evaluation idea.

## License

[MIT](LICENSE). The upstream copyright notice is kept.
