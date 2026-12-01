# Grafana Alerting

Two ways in. Both have a provisioning file in [`provisioning/`](provisioning/) and a step-by-step below.

| | Opsgenie contact point | Webhook contact point |
| --- | --- | --- |
| Use it when | You already page through Opsgenie, or you want resolved alerts to resolve the page | You start fresh and want a plain webhook |
| File | [`opsgenie-contact-point.yaml`](provisioning/opsgenie-contact-point.yaml) | [`webhook-contact-point.yaml`](provisioning/webhook-contact-point.yaml) |
| Resolves the page when the alert clears | Yes (*Auto close incidents*) | No |

Values come from TeamPager, **Organization → Integrations** (the key: owners only).

## Opsgenie contact point, step by step

1. In TeamPager, open **Organization → Integrations → Opsgenie API**. Copy the Grafana **Alert API URL** (your org id is already in it) and the key.
2. In Grafana, go to **Alerts & IRM → Alerting → Notification configuration → Contact points** (older versions: **Alerting → Contact points**).
3. Edit your Opsgenie contact point, or create one with the **Opsgenie** integration.
4. Set two fields:

   ```text
   Alert API URL   https://hooks.teampager.io/opsgenie/YOUR_ORG_ID/v2/alerts
   API key         YOUR_INGEST_SECRET
   ```

   Keep `/v2/alerts` at the end: Grafana posts to the URL exactly as typed.
5. Leave **Auto close incidents** on. That's what resolves the page when the alert clears.
6. Press **Test** (it pages whoever is on call), then **Save contact point**.

Test errors: `401` = wrong or rotated key. `404` = the URL is missing `/v2/alerts` or the org id is wrong.

**Run both for a week.** Instead of editing the old contact point, add a second Opsgenie contact point named *TeamPager* with the new URL and key, and route the same labels to both (a policy with *Continue matching subsequent sibling nodes* on, or a second policy). Remove the Opsgenie one when you trust the new path.

**What carries over.** The alert title becomes the page title. Repeat notifications don't page twice while the page is open; the same alert firing after it resolved is a new page. Priority and tags are kept, not acted on. Responders are ignored: the board's rota and chain decide who is paged.

## Webhook contact point, step by step

1. **Contact points → + Add contact point**, integration **Webhook**.
2. **URL**: `https://hooks.teampager.io/webhooks/YOUR_ORG_ID` · **HTTP Method**: `POST`.
3. **Authentication**: Header Scheme `Bearer`, Credentials `YOUR_INGEST_SECRET`. No Bearer field? Add an extra header `X-Webhook-Key: YOUR_INGEST_SECRET`.
4. **Custom Payload** (Grafana 12+):

   ```text
   {
     "summary": {{ printf "%q" (or .CommonAnnotations.summary .CommonLabels.alertname "alert") }},
     "dedupKey": {{ printf "%q" .GroupKey }}
   }
   ```

5. Turn on **Disable resolved message**. A resolved POST with the same `dedupKey` would page the first person again.
6. **Test**, then save.

## Choose the board

Opsgenie contact point: add `boards/YOUR_BOARD_ID/` after the org id, before `v2/alerts`. Webhook: add `?scheduleId=YOUR_BOARD_ID`. Otherwise pages go to your oldest board.

Guides:
[Grafana: point your Opsgenie contact point somewhere else](https://www.teampager.io/grafana-opsgenie?utm_source=github&utm_medium=examples) ·
[Make a Grafana alert ring a phone](https://www.teampager.io/grafana-alert-phone-call?utm_source=github&utm_medium=examples)
