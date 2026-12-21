#!/usr/bin/env bash
# Validates the outcome-writer plugin repo. Prints one FAIL line per problem; exits 1 if any.
cd "$(dirname "$0")/.." || exit 1
fails=0
fail() { echo "FAIL: $1"; fails=$((fails + 1)); }

MP=.claude-plugin/marketplace.json
PJ=plugins/outcome-writer/.claude-plugin/plugin.json
SK=plugins/outcome-writer/skills/outcome-writer
SKILL=$SK/SKILL.md
REF=$SK/references/template-and-example.md
NOTICE=THIRD-PARTY-NOTICES.md

# (a) manifests parse and match
for f in "$MP" "$PJ"; do
  python3 -m json.tool "$f" >/dev/null 2>&1 || fail "$f missing or not valid JSON"
done
if [ -f "$MP" ]; then
  python3 - "$MP" <<'PY' || fail "marketplace.json must list plugin outcome-writer with source ./plugins/outcome-writer"
import json, sys
d = json.load(open(sys.argv[1]))
ok = any(p.get("name") == "outcome-writer" and p.get("source") == "./plugins/outcome-writer"
         for p in d.get("plugins", []))
sys.exit(0 if ok else 1)
PY
fi

# (b) skill front matter
if [ -f "$SKILL" ]; then
  [ "$(head -1 "$SKILL")" = "---" ] || fail "SKILL.md must start with front matter"
  grep -q '^name: outcome-writer$' "$SKILL" || fail "SKILL.md needs 'name: outcome-writer'"
  grep -Eq '^description: .+' "$SKILL" || fail "SKILL.md needs a non-empty description"
else
  fail "$SKILL missing"
fi

# (c) OpenSpec: only the version check and the install may appear
if [ -d "$SK" ]; then
  if grep -rEq 'openspec (new|list|init|status|instructions|show|validate|archive|update)' "$SK"; then
    fail "skill must not use openspec commands other than --version and the install"
  fi
  for s in 'openspec --version' 'https://openspec.dev/cli/install.sh' '@fission-ai/openspec'; do
    grep -qF -- "$s" "$SKILL" 2>/dev/null || fail "SKILL.md must contain: $s"
  done
fi

# (d) license notice
if [ -f "$NOTICE" ]; then
  grep -q 'FISSION AI INC' "$NOTICE" || fail "$NOTICE needs 'FISSION AI INC'"
  grep -q 'Permission is hereby granted' "$NOTICE" || fail "$NOTICE needs the MIT license text"
else
  fail "$NOTICE missing"
fi

# (e) template headings, in order
if [ -f "$REF" ]; then
  prev=0
  for h in 'Goal' 'Current behaviour' 'Expected behaviour' 'Acceptance criteria' \
           'Rules and edge cases' 'Out of scope' 'References' 'Decisions already made' 'Technical notes'; do
    n=$(grep -n "^## $h" "$REF" | head -1 | cut -d: -f1)
    if [ -z "$n" ]; then fail "$REF missing heading '## $h'"
    elif [ "$n" -le "$prev" ]; then fail "$REF heading '## $h' is out of order"
    else prev=$n; fi
  done
else
  fail "$REF missing"
fi

# (f) required sections
for h in '## Before you start: OpenSpec check' '## Reading the project (only when a project is open)'; do
  grep -qF -- "$h" "$SKILL" 2>/dev/null || fail "SKILL.md missing heading '$h'"
done

# (f2) read-only limits: commands are restricted and secrets are kept out of searches
for s in 'The only commands you may run' 'out of every search' '*.pem'; do
  grep -qF -- "$s" "$SKILL" 2>/dev/null || fail "SKILL.md must contain: $s"
done

# (h) ChatGPT version: generated from the skill, under the 8,000-character limit, no OpenSpec or project reading
CG=chatgpt/instructions.md
if [ -f "$CG" ]; then
  [ "$(wc -m < "$CG")" -le 8000 ] || fail "$CG is over 8,000 characters"
  ! grep -qi 'openspec' "$CG" || fail "$CG must not mention OpenSpec"
  grep -qF 'Copy and paste' "$CG" || fail "$CG missing the final output format"
  bash scripts/build-chatgpt.sh --check >/dev/null 2>&1 || fail "chatgpt/ is out of date: run bash scripts/build-chatgpt.sh"
else
  fail "$CG missing"
fi

# (i) committed zip for Claude chat matches the skill
ZIP=downloads/outcome-writer.zip
if [ -f "$ZIP" ]; then
  t=$(mktemp -d)
  unzip -qo "$ZIP" -d "$t" && diff -rq "$SK" "$t/outcome-writer" 2>&1 | grep -v 'THIRD-PARTY-NOTICES.md' | grep -q . \
    && fail "$ZIP is out of date: run bash scripts/build-zip.sh"
  rm -rf "$t"
else
  fail "$ZIP missing"
fi

# (g) official validator, when available
if command -v claude >/dev/null 2>&1; then
  claude plugin validate . >/dev/null 2>&1 || fail "claude plugin validate . failed"
fi

[ "$fails" -eq 0 ] && echo "OK: all checks passed"
[ "$fails" -eq 0 ]
