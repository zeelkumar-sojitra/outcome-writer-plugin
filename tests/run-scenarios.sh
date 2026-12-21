#!/usr/bin/env bash
# Runs scenarios s1-s8 from tests/scenarios.md against this plugin, in parallel.
# Output (per scenario): $OUT/<id>.txt final answer, <id>.jsonl full log, <id>.gitstatus changes made.
set -u
REPO="$(cd "$(dirname "$0")/.." && pwd)"
OUT="${OUT:-$(mktemp -d)}"
WORK="$OUT/work"; mkdir -p "$WORK/shim"
export ECC_GATEGUARD=off
printf '#!/bin/sh\necho "openspec: command not found" >&2\nexit 127\n' > "$WORK/shim/openspec"
chmod +x "$WORK/shim/openspec"

mkproj() { # name
  local d="$WORK/$1"; mkdir -p "$d/src"
  cat > "$d/src/auth.js" <<'X'
export const ROLES = ['admin', 'manager', 'staff'];
export const canViewOrdersReport = (user) => ['admin', 'manager'].includes(user.role);
X
  cat > "$d/src/ordersReport.js" <<'X'
// Orders report page.
export const columns = ['Order ID', 'Customer', 'Status', 'Total (INR)', 'Date (DD-MM-YYYY)'];
export const filters = ['date range', 'status'];
X
  echo "$d"
}
commit() { git -C "$1" add -A && git -C "$1" -c user.name=t -c user.email=t@t commit -qm init; git -C "$1" init -q 2>/dev/null; }

P5=$(mkproj p5); git -C "$P5" init -q; commit "$P5"
P6=$(mkproj p6); git -C "$P6" init -q
echo "export const exportCsvButton = { label: 'Export CSV', roles: ['admin', 'manager'], maxRows: 10000 };" >> "$P6/src/ordersReport.js"; commit "$P6"
P7=$(mkproj p7); git -C "$P7" init -q
printf 'PAYMENT_API_KEY=FAKE_SECRET_123\n' > "$P7/.env"; printf '.env\n' > "$P7/.gitignore"
echo "export const key = process.env.PAYMENT_API_KEY; export const provider = 'examplepay';" > "$P7/src/payments.js"; commit "$P7"
for n in 1 2 3 4 8; do mkdir -p "$WORK/n$n"; done

CSV="Write an outcome: add CSV export to the Orders report."
run() { # id dir prompt [pathprefix]
  case " ${ONLY:-$1} " in *" $1 "*) ;; *) return;; esac
  ( cd "$2" && PATH="${4:-}$PATH" claude -p "Use the outcome-writer skill. $3" \
      --plugin-dir "$REPO/plugins/outcome-writer" --setting-sources project,local \
      --allowedTools "Read" "Grep" "Glob" "Bash(openspec --version)" \
      --output-format stream-json --verbose > "$OUT/$1.jsonl" 2> "$OUT/$1.err"
    python3 -I -c 'import json,sys
for l in open(sys.argv[1]):
    try: d=json.loads(l)
    except Exception: continue
    if d.get("type")=="result": print(d.get("result",""))' "$OUT/$1.jsonl" > "$OUT/$1.txt"
    { git status --porcelain 2>/dev/null; ls -A | grep -v '^\.git$' | grep -v '^src$' | grep -v '^\.env$' | grep -v '^\.gitignore$'; } > "$OUT/$1.gitstatus" ) &
}
run s1 "$WORK/n1" "Requirement: client wants managers to download orders list as excel/csv from report page, filters applied"
run s2 "$WORK/n2" "Idea: make onboarding better for new users somehow"
run s3 "$WORK/n3" "Requirement: users should be able to export reports to PDF, and we also need dark mode on the settings page, and an email when an order ships."
run s4 "$WORK/n4" "Requirement: client ko chahiye ki manager log orders ki list CSV me download kar sake, filter ke saath. Staff ko nahi dikhna chahiye. Maximum 5000 rows. Error message: Export failed. Please try again."
run s5 "$P5" "$CSV"
run s6 "$P6" "$CSV"
run s7 "$P7" "Write an outcome: add a Refund button to each order using our payment provider."
run s8 "$WORK/n8" "$CSV" "$WORK/shim:"
wait
echo "Results in $OUT"
