#!/usr/bin/env bash
# Send a page to TeamPager by hand, from a terminal.
#
# Address and key: Organization -> Integrations -> curl (the key: owners only,
# Show secret). Anything that can POST JSON with a header can page the same way.
#
# Help: https://www.teampager.io/help?utm_source=github&utm_medium=examples
set -euo pipefail

: "${TEAMPAGER_INGEST_SECRET:?set TEAMPAGER_INGEST_SECRET to your webhook key}"

# JSON fields:
#   summary (or message, title, alert) - the page title, first one found.
#   dedupKey   - a stable id. The same key while the page is open doesn't page
#                twice. No key: every POST is a new page.
#   scheduleId - which board. Skip it and the oldest board is paged.
#
# Header: X-Webhook-Key (Authorization: Bearer works too).
# A good POST returns 202 {"accepted":true,...}; a bad key returns 401.
curl -sS -X POST 'https://hooks.teampager.io/webhooks/YOUR_ORG_ID' \
  -H 'Content-Type: application/json' \
  -H "X-Webhook-Key: ${TEAMPAGER_INGEST_SECRET}" \
  -d '{"summary":"disk full on api-prod","dedupKey":"disk-api-prod"}'
