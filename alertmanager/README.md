# Prometheus Alertmanager

| File | Use it when |
| --- | --- |
| [`opsgenie-receiver.yml`](opsgenie-receiver.yml) | You already have an `opsgenie_configs` receiver. Change `api_url` and `api_key`; everything else stays. Resolved alerts resolve the page. |
| [`run-both.yml`](run-both.yml) | You want Opsgenie and TeamPager to get the same alerts while you switch. |

**Starting fresh?** Use the same `opsgenie_configs` receiver: you don't need an Opsgenie account. Alertmanager's plain `webhook_configs` can't shape its JSON body, so it can't send a page title or a stable key; the Opsgenie format carries both, and resolves the page when the alert resolves.

Values come from TeamPager, **Organization → Integrations** (the key: owners only, **Show secret**).

**What carries over with the Opsgenie format**

- `message` becomes the page title.
- Repeats of the same alert group don't page twice while the page is open.
- With `send_resolved` on (the default), the page resolves when the alert resolves and the chain stops.
- The same alert firing again after it resolved is a new page.
- `description`, `priority`, `tags` and `details` are kept with the page. `responders`, `update_alerts`, notes and acknowledgements are ignored: the board's rota and chain decide who is paged, and only people ack.

**Choose the board.** Add `boards/YOUR_BOARD_ID/` after the org id. Without it, pages go to your oldest board.

**Ring a phone.** Add a **Phone call** channel to your pager in TeamPager (your name → **My pager**) and the same alerts call the on-call person, who presses 1 to acknowledge.

Guides:
[Alertmanager: replace Opsgenie](https://www.teampager.io/alertmanager-opsgenie?utm_source=github&utm_medium=examples) ·
[Make an Alertmanager alert ring a phone](https://www.teampager.io/alertmanager-phone-call?utm_source=github&utm_medium=examples)
