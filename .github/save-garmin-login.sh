#!/usr/bin/env bash
# Put the Garmin tokens that this run's sync refreshed back into the GARMINTOKENS secret, so the
# next run starts from them and not from the login's first ones (README, "Keeping the login alive").
# Called last by sync.yml and statement.yml, with TOKENS (the file argo.sync wrote to
# GARMINTOKENS_OUT) and GH_TOKEN (ARGO_SECRETS_TOKEN: GITHUB_TOKEN cannot write secrets).
# No file means Garmin did not refresh the login this run: nothing to do. No token is ever printed.
set -euo pipefail

if [ ! -s "${TOKENS:-}" ]; then
  echo "login unchanged"
  exit 0
fi
if [ -z "${GH_TOKEN:-}" ]; then
  echo "::warning title=Garmin login not saved::Garmin refreshed the login but ARGO_SECRETS_TOKEN is not set, so GARMINTOKENS was not updated and will stop working in time. See README, Keeping the login alive."
  rm -f "$TOKENS"
  exit 0
fi
gh secret set GARMINTOKENS -R "$GITHUB_REPOSITORY" < "$TOKENS"
rm -f "$TOKENS"
echo "GARMINTOKENS updated"
