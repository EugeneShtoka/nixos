#!/usr/bin/env zsh
# One-time OAuth2 authorization for msmtp + goimapnotify
# Reuses gmailieer's client_id/secret, gets https://mail.google.com/ scope

CREDS=~/.local/share/mail/$PERSONAL_EMAIL/.credentials.gmailieer.json
TOKENFILE=~/.cache/mutt_oauth2/$PERSONAL_EMAIL.gpg

CLIENT_ID=$(python3 -c "import json; d=json.load(open('$CREDS')); print(d['client_id'])")
CLIENT_SECRET=$(python3 -c "import json; d=json.load(open('$CREDS')); print(d['client_secret'])")

python3 "$MUTT_OAUTH2" \
  --verbose \
  --authorize \
  --authflow localhostauthcode \
  --provider google \
  --email $PERSONAL_EMAIL \
  --client-id "$CLIENT_ID" \
  --client-secret "$CLIENT_SECRET" \
  "$TOKENFILE"
