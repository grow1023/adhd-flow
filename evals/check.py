#!/usr/bin/env python3
"""Check adhd-flow responses against evals/cases.jsonl. Standard library only.

Input: a JSONL file with one object per line: {"case_id": "...", "response": "..."}.
Exit 0 when every check passes, exit 1 when a check fails, exit 2 on bad input.
"""
import argparse
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent
FENCE = re.compile(r"```mermaid[ \t]*\n(.*?)```", re.S)
CODE = re.compile(r"```.*?```", re.S)
FORBIDDEN = re.compile(r"^\s*(style|classDef|class|linkStyle|subgraph)\b", re.M)
TIME = re.compile(r"\d+(?:\s*[~\-–]\s*\d+)?\s*(?:분|시간|작업일|(?:minutes?|hours?)\b)")
LABEL = re.compile(r"추정|예상|측정|기록|estimat|measured|guess", re.I)
NOW = re.compile(r"지금|\bnow\b", re.I)
NEXT = re.compile(r"^\s*(?:\*\*)?(?:다음|Next)(?: 할 일)?(?:\*\*)?\s*[:：]", re.M)
MAX_NODES = 12


def flow_nodes(body):
    nodes = set()
    for line in body.splitlines()[1:]:
        line = re.sub(r"\|[^|]*\|", "", line)
        line = re.sub(r'"[^"]*"', "", line)
        line = re.sub(r"\[[^\]]*\]|\([^)]*\)|\{[^}]*\}", "", line)
        for part in re.split(r"-\.->|==>|-->|---|&", line):
            m = re.match(r"\s*([A-Za-z_]\w*)", part)
            if m and m.group(1) not in ("direction", "end", "click"):
                nodes.add(m.group(1))
    return len(nodes)


def node_count(body):
    head = body.strip().split()[0] if body.strip() else ""
    if head in ("flowchart", "graph"):
        return flow_nodes(body)
    if head == "mindmap":
        return len([l for l in body.splitlines()[1:] if l.strip()])
    return 0


def check_case(case, text):
    errors = []
    charts = FENCE.findall(text)
    if case["chart"] == "required" and not charts:
        errors.append("no mermaid diagram")
    if case["chart"] == "forbidden" and charts:
        errors.append("mermaid diagram in a reply that must not have one")
    for body in charts:
        if FORBIDDEN.search(body):
            errors.append("diagram uses style, classDef or subgraph")
        n = node_count(body)
        if n > MAX_NODES:
            errors.append(f"diagram has {n} nodes (max {MAX_NODES})")
    if case.get("now"):
        maps = charts + [l for l in text.splitlines() if "→" in l]
        if not any(NOW.search(m) for m in maps):
            errors.append("no 'now' mark in the diagram or text map")
    tail = "\n".join([l for l in text.splitlines() if l.strip()][-15:])
    if case.get("next") is True and not NEXT.search(tail):
        errors.append("no 'Next:' line near the end")
    if case.get("next") == "forbidden" and NEXT.search(text):
        errors.append("invented 'Next:' line in a reply with nothing open")
    prose = CODE.sub("", text)
    blocks = [b for b in re.split(r"\n\s*\n", prose) if b.strip()]
    for i, block in enumerate(blocks):
        if TIME.search(block):
            context = block + (blocks[i - 1] if i else "")
            if not LABEL.search(context):
                errors.append("time number without an estimate or measurement label: "
                              + TIME.search(block).group(0))
    return errors


def load_jsonl(path):
    rows = []
    for n, line in enumerate(Path(path).read_text(encoding="utf-8").splitlines(), 1):
        if line.strip():
            try:
                rows.append(json.loads(line))
            except json.JSONDecodeError as exc:
                raise SystemExit(f"{path}:{n}: bad JSON: {exc.msg}")
    return rows


def selftest():
    fence = "```"
    good = ("Step 3 of 5.\n\n" + fence + "mermaid\nflowchart LR\n  A[Schema ✓] --> B[Backfill now] --> C[Verify]\n"
            + fence + "\n\nBackfill takes about 10 minutes (estimate).\n\nNext: run the backfill script.")
    case = {"id": "t", "chart": "required", "now": True, "next": True}
    assert check_case(case, good) == [], check_case(case, good)
    assert "no mermaid diagram" in check_case(case, "Next: run it.")
    assert any("label" in e for e in check_case(case, good.replace(" (estimate)", "")))
    styled = good.replace("C[Verify]", "C[Verify]\n  style A fill:#f00")
    assert any("style" in e for e in check_case(case, styled))
    big = fence + "mermaid\nflowchart LR\n" + "".join(f"  N{i} --> N{i+1}\n" for i in range(13)) + fence + "\nNext: x"
    assert any("nodes" in e for e in check_case({"chart": "any", "now": False, "next": True}, big))
    neg = {"id": "n", "chart": "forbidden", "now": False, "next": "forbidden"}
    assert check_case(neg, "102") == []
    assert check_case(neg, good) != []
    assert any("invented" in e for e in check_case(neg, "102\n\nNext: check it with a calculator."))
    ko = {"id": "k", "chart": "any", "now": False, "next": False}
    assert any("label" in e for e in check_case(ko, "백필은 10분이 걸립니다."))
    assert any("label" in e for e in check_case(ko, "5~10분쯤 걸립니다."))
    assert check_case(ko, "5~10분쯤 걸릴 것으로 추정합니다.") == []
    print("selftest PASS: 11 checks")


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("responses", nargs="?")
    ap.add_argument("--cases", default=str(ROOT / "cases.jsonl"))
    ap.add_argument("--selftest", action="store_true")
    args = ap.parse_args()
    if args.selftest:
        selftest()
        return 0
    if not args.responses:
        ap.error("give a responses JSONL file or --selftest")
    cases = {c["id"]: c for c in load_jsonl(args.cases)}
    rows = load_jsonl(args.responses)
    if not rows:
        print("FAIL: no responses")
        return 2
    failed = 0
    for row in rows:
        case = cases.get(row.get("case_id"))
        if case is None:
            print(f"FAIL {row.get('case_id')}: unknown case id")
            failed += 1
            continue
        errors = check_case(case, row.get("response", ""))
        status = "PASS" if not errors else "FAIL"
        print(f"{status} {case['id']}" + ("" if not errors else ": " + "; ".join(errors)))
        failed += bool(errors)
    missing = sorted(set(cases) - {r.get("case_id") for r in rows})
    for cid in missing:
        print(f"MISSING {cid}")
    print(f"{len(rows) - failed}/{len(rows)} passed, {len(missing)} missing")
    return 1 if failed or missing else 0


if __name__ == "__main__":
    sys.exit(main())
