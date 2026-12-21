#!/usr/bin/env bash
# Generates chatgpt/ (Custom GPT files) from the Claude skill so the two cannot drift.
#   bash scripts/build-chatgpt.sh          write chatgpt/instructions.md and chatgpt/template-and-example.md
#   bash scripts/build-chatgpt.sh --check  exit 1 if the committed files differ from what would be generated
set -euo pipefail
cd "$(dirname "$0")/.."
SK=plugins/outcome-writer/skills/outcome-writer
out=$(mktemp -d); trap 'rm -rf "$out"' EXIT

python3 -I - "$SK/SKILL.md" "$out/instructions.md" <<'PY'
import re, sys
src, dst = sys.argv[1:3]
body = open(src).read().split("---", 2)[2].lstrip("\n")
secs = re.split(r'(?m)^(?=## )', body)
drop = ("## Before you start: OpenSpec check", "## Reading the project")
keep = [x for x in secs if not x.startswith(drop)]
text = "".join(keep)
# ChatGPT cannot run commands, so the install exception goes.
text, n = re.subn(r'The only exception is the OpenSpec install\s+above, after the writer says yes\.\s*', '', text)
assert n == 1, "install exception sentence not found"
text = text.replace("`references/template-and-example.md`", "the knowledge file `template-and-example.md`")
here = """## How you work here

You are a custom GPT. You cannot open the writer's project or run anything, so
work from their words and whatever they paste or upload. Never ask them to
share code. Do not create downloadable files either.

"""
template = """## Template (exact headings, in this order)

Open the knowledge file `template-and-example.md` before you write: it has the
full writing rules and a worked example.

```
## Goal
## Current behaviour   (only for a bug or a change to something existing)
## Expected behaviour  (numbered steps, then "Exact texts:")
## Acceptance criteria (AC1, AC2 ... each Given / When / Then; include an error or permission case)
## Rules and edge cases
## Out of scope
## References
## Decisions already made
## Technical notes     (only if the writer gave them)
```

Write each acceptance criterion on one line, like this:
`- AC1: Given <state>, when <action>, then <exact result>.`
Leave out a section that does not apply. Never write "N/A".

"""
head, rest = text.split("## Chat is enough. Code is optional", 1)
text = head + here + "## Chat is enough. Code is optional" + rest
text = text.replace("## Final output format", template + "## Final output format", 1)
open(dst, "w").write(text.rstrip("\n") + "\n")
PY
cp "$SK/references/template-and-example.md" "$out/template-and-example.md"

if [ "${1:-}" = "--check" ]; then
  diff -q "$out/instructions.md" chatgpt/instructions.md && diff -q "$out/template-and-example.md" chatgpt/template-and-example.md
else
  mkdir -p chatgpt && cp "$out/instructions.md" "$out/template-and-example.md" chatgpt/
  echo "instructions.md: $(wc -m < chatgpt/instructions.md | tr -d ' ') characters (limit 8000)"
fi
