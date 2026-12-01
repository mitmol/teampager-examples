#!/usr/bin/env bash
# Page TeamPager with everything in the URL: no header, no JSON.
#
# For cron, an uptime checker, a NAS: anything that can open a URL but can't set
# a header. Hitting this URL creates a page. It is not a heartbeat (see ../heartbeat/).
#
# Off by default. An owner turns it on in Organization -> Integrations ->
# Webhook URL, then shows the URL token. This token is not the webhook key.
# Anyone with the URL can page your team, and bots or mail scanners may open
# links: keep it private. Rotate URL token kills it.
#
# Help: https://www.teampager.io/help?utm_source=github&utm_medium=examples
set -euo pipefail

: "${TEAMPAGER_URL_TOKEN:?set TEAMPAGER_URL_TOKEN to your Webhook URL token}"

# k        = the URL token (always in the query, never in the path)
# summary  = the page title (title / message work too)
# dedupKey = optional: the same key while the page is open doesn't page twice
# scheduleId (optional) = which board
curl -fsS "https://hooks.teampager.io/webhooks/YOUR_ORG_ID?k=${TEAMPAGER_URL_TOKEN}&summary=disk-full&dedupKey=disk-1"

# GET and POST (without a header) both work. While the Webhook URL is off, they return 401.
