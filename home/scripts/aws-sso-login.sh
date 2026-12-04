#!/usr/bin/env bash
# AWS SSO login by device code, so it can be approved from any device (OliveTin's "AWS login").
# Prints only the code and the link that autofills it, then waits for the approval like the CLI.
set -o pipefail
[[ -n $AWS_PROFILE ]] || . ~/.config/private/env.sh
# A login still waiting on an unseen code holds OliveTin's slot until it times out; start over instead.
pkill -f 'aws-wrappe[d] sso login --use-device-code' && sleep 1
aws sso login --use-device-code --no-browser "$@" 2>&1 |
  awk '/^[A-Z0-9]{4}-[A-Z0-9]{4}$/ {print "Code: " $0} f {print; f=0} /^Alternatively/ {f=1}
       /[Ss]uccess|[Ee]rror/ {print} {fflush()}'
