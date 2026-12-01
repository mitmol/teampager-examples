# Send a page to TeamPager by hand, from PowerShell.
#
# Address and key: Organization -> Integrations -> curl (the key: owners only,
# Show secret).
#
# Help: https://www.teampager.io/help?utm_source=github&utm_medium=examples

# Your webhook key, from the environment rather than the script.
$secret = $env:TEAMPAGER_INGEST_SECRET

# summary = the page title. dedupKey = a stable id: the same key while the page
# is open doesn't page twice. Add "scheduleId" to pick a board (default: oldest).
# A good POST returns 202; a bad key returns 401.
Invoke-RestMethod -Method POST `
  -Uri "https://hooks.teampager.io/webhooks/YOUR_ORG_ID" `
  -Headers @{ "X-Webhook-Key" = $secret; "Content-Type" = "application/json" } `
  -Body '{"summary":"disk full on api-prod","dedupKey":"disk-api-prod"}'
