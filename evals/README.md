# Evaluation

`cases.jsonl` holds 10 Korean prompts. Each case says what the checker expects:

| field | values | meaning |
|---|---|---|
| `chart` | `required`, `forbidden` | A Mermaid diagram must or must not appear |
| `now` | `true`, `false` | A diagram or text map must carry a "now" mark |
| `next` | `true`, `false`, `"forbidden"` | A "Next:" line must appear near the end, or must not appear |

Every case also checks diagram limits (12 nodes, no style, classDef or subgraph) and time labels (a number of minutes or hours needs "estimate" or "measured" nearby).

## Run

1. Run each prompt with the skill active and collect one JSON line per answer: `{"case_id": "...", "response": "..."}`.
2. Check the file:

```bash
python3 evals/check.py responses.jsonl
```

One way to get an answer with the skill active, from an empty folder:

```bash
claude -p --model claude-opus-5-5 --tools "" --no-session-persistence --output-format json \
  --append-system-prompt-file skill-body.txt "<prompt>"
```

`skill-body.txt` is `skills/adhd-flow/SKILL.md` without its frontmatter. Each call is a paid model call.

The checker uses regular expressions. It finds missing structure. It does not judge whether an answer is correct or helpful.
