#!/usr/bin/env bash
# plugin_gate — HARD. Plugin and marketplace manifests are valid JSON, name the skill, and match VERSION.
set -u
ROOT="${1:-$(pwd)}"; case "$ROOT" in --*) ROOT="$(pwd)";; esac
out=$(python3 -I - "$ROOT" <<'PY' 2>&1
import json, sys, pathlib
root = pathlib.Path(sys.argv[1])
errs = []
try:
    p = json.loads((root / ".claude-plugin/plugin.json").read_text(encoding="utf-8"))
    m = json.loads((root / ".claude-plugin/marketplace.json").read_text(encoding="utf-8"))
    v = (root / "VERSION").read_text(encoding="utf-8").strip()
except Exception as exc:
    print(f"cannot read manifests: {exc}"); sys.exit(1)
if p.get("name") != "adhd-flow": errs.append("plugin.json name is not adhd-flow")
if p.get("version") != v: errs.append(f"plugin.json version {p.get('version')} != VERSION {v}")
plugins = m.get("plugins") or []
if not plugins or plugins[0].get("name") != "adhd-flow" or plugins[0].get("source") != "./":
    errs.append("marketplace.json must list adhd-flow with source ./")
if not (root / "skills/adhd-flow/SKILL.md").is_file(): errs.append("skills/adhd-flow/SKILL.md missing")
print("\n".join(errs)); sys.exit(1 if errs else 0)
PY
); rc=$?
if [ "$rc" -ne 0 ]; then printf 'FAIL[plugin]: %s\n' "$out" >&2; printf 'FIX[plugin]: fix .claude-plugin/*.json so name, source and version match VERSION\n' >&2; exit 1; fi
exit 0
