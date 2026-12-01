# Heartbeats

A heartbeat is a job that checks in on a schedule: a backup, a cron, a batch. If it goes quiet, someone gets paged. In TeamPager each heartbeat is one URL; your job calls it when it finishes.

| File | Scheduler |
| --- | --- |
| [`crontab`](crontab) | cron |
| [`systemd/backup.service`](systemd/backup.service) + [`systemd/backup.timer`](systemd/backup.timer) | systemd timer |
| [`kubernetes/cronjob.yaml`](kubernetes/cronjob.yaml) | Kubernetes CronJob |
| [`ping.ps1`](ping.ps1) | PowerShell / Windows Task Scheduler |

**Create the heartbeat.** In TeamPager, **Organization → Integrations → Heartbeats → Add a heartbeat** (owners only): a name, **Every** (1 minute to 7 days), **Grace** (1 minute to 24 hours) and the board to page. Copy the URL, shown once:

```text
https://hooks.teampager.io/heartbeat?k=YOUR_HEARTBEAT_TOKEN
```

**The ping.** `GET`, `POST` or `HEAD`, no header. The answer is `200 {"ok":true}`; a wrong or missing token gets `401`.

```bash
your-job && curl -fsS -m 10 --retry 3 "https://hooks.teampager.io/heartbeat?k=YOUR_HEARTBEAT_TOKEN" > /dev/null
```

```powershell
if ($?) { Invoke-RestMethod -TimeoutSec 10 "https://hooks.teampager.io/heartbeat?k=YOUR_HEARTBEAT_TOKEN" | Out-Null }
```

**When it goes quiet.** Past last ping + Every + Grace, the heartbeat turns **Down — paged** and the board's escalation chain starts. One page per silence. When the job pings again the heartbeat is **Up**, but the page stays open until someone acks or resolves it. A paused heartbeat never pages.

**Limits.** 20 heartbeats per organization on Free, 100 on Standard.

**Coming from Opsgenie?** Replace each `api.opsgenie.com/v2/heartbeats/{name}/ping` call (with its `GenieKey` header) by the heartbeat's URL. The Opsgenie-compatible address takes alerts, not heartbeat pings.

Guide: [Opsgenie heartbeats: where to move them](https://www.teampager.io/opsgenie-heartbeats?utm_source=github&utm_medium=examples)
