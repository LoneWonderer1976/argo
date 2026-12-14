#!/usr/bin/env bash
# Close every OTHER open statement issue whose week the ledger now says is paid (14/12/2026, Ben:
# "Yes, close them"). A reply of "paid all" settles every unpaid week up to its own, but only the
# issue it was written on closed, so the older weeks' statements stayed open on GitHub though
# paid. Each issue's hidden `argo-week` marker says its week; a week still owed is left open.
# Run by paid.yml after a paid reply, with the ledger already written. Needs GH_TOKEN.
#
#   bash .github/close-paid-statements.sh REPLIED_ISSUE [--dry-run]
set -euo pipefail
N=$1
DRY=${2:-}
gh issue list --state open -L 100 --json number,title,body > open-issues.json
python - "$N" > to-close.txt <<'EOF'
import json, re, sys
from argo import score
paid = {w["monday"] for w in score.build()["weeks"] if w["status"] == "paid"}
for i in json.load(open("open-issues.json", encoding="utf-8")):
    m = re.search(r"<!-- argo-week: (\d{4}-\d{2}-\d{2}) -->", i["body"] or "")
    if i["title"].startswith("Argo statement:") and str(i["number"]) != sys.argv[1] and m and m.group(1) in paid:
        print(i["number"])
EOF
for n in $(cat to-close.txt); do
  if [ "$DRY" = "--dry-run" ]; then echo "would close #$n"; continue; fi
  gh issue close "$n" --comment "Paid: settled by the reply on #$N." || true
done
