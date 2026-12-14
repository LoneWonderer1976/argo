#!/usr/bin/env bash
# Open the statement issue for the last completed week, if none has been opened for it -- GitHub
# emails Ben about the new issue, and that is the statement email. Two callers, as with the bounty
# (14/12/2026, when 7-13 Dec's had not come by Monday morning): statement.yml on Monday at 00:17
# UTC, and every hourly sync, which cron-job.org starts at :37. GitHub's own schedule is best-effort
# and had run the statement five to eight hours late each Monday; the hourly sync sends it at the
# first :37 after midnight instead. The issue's hidden `argo-week` marker says which week it is, so
# the two never send a week twice; a paid week is never sent (argo.statement). Needs GH_TOKEN.
#
#   bash .github/send-statement.sh            the last completed week, once
#   bash .github/send-statement.sh MONDAY     that week, sent again even if it has been sent
set -euo pipefail
WEEK=${1:-}
if [ -z "$WEEK" ]; then
  LAST=$(python -c 'from argo.weeks import last_week; print(last_week())')
  # the list call, not --search: GitHub's search index lags, and the other caller may have opened
  # the issue a minute ago (the two queue on the argo-data group). About two issues a week, so 60
  # reach back far past last week.
  if gh issue list --state all -L 60 --json body --jq '.[].body' | grep -qF "<!-- argo-week: $LAST -->"; then
    echo "the statement for the week of $LAST has been opened already"
    exit 0
  fi
  TITLE=$(python -m argo.statement --issue-file body.md)
else
  TITLE=$(python -m argo.statement --issue-file body.md --week "$WEEK")
fi
if [ -z "$TITLE" ]; then exit 0; fi        # that week is already paid: nothing to send
gh issue create --title "$TITLE" --body-file body.md
