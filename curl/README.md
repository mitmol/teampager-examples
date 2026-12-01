# Send a page by hand

| File | What |
| --- | --- |
| [`send-page.sh`](send-page.sh) | `curl` POST with the webhook key in a header |
| [`send-page.ps1`](send-page.ps1) | The same in PowerShell |
| [`page-url.sh`](page-url.sh) | Everything in the URL, for tools that can't set a header |

```bash
curl -sS -X POST 'https://hooks.teampager.io/webhooks/YOUR_ORG_ID' \
  -H 'Content-Type: application/json' \
  -H 'X-Webhook-Key: YOUR_INGEST_SECRET' \
  -d '{"summary":"disk full on api-prod","dedupKey":"disk-api-prod"}'
```

**JSON fields**

| Field | Meaning |
| --- | --- |
| `summary` (or `message`, `title`, `alert`) | The page title, first one found |
| `dedupKey` | A stable id. The same key while the page is open doesn't page twice. No key: every POST is a new page. |
| `scheduleId` | Which board. Skip it and the oldest board is paged. |

A good POST returns `202`. A bad key returns `401`. `Authorization: Bearer YOUR_INGEST_SECRET` works in place of `X-Webhook-Key`.

Prefer a button? **Page now** on the Alerts screen pages a board from the app.

Help: [Sending alerts to TeamPager](https://www.teampager.io/help?utm_source=github&utm_medium=examples)
