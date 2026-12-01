# TeamPager examples

Copy-paste configuration for sending alerts to [TeamPager](https://www.teampager.io/?utm_source=github&utm_medium=examples) — on-call schedules, escalations and phone calls for small ops teams, priced per organization, not per seat.

Each folder is one alert source. Every file is commented and uses placeholders only: replace them with the values from **Organization → Integrations** in TeamPager, where your org id is already filled in.

| Placeholder | What it is | Where to find it |
| --- | --- | --- |
| `YOUR_ORG_ID` | Your organization id | In every address under **Organization → Integrations** |
| `YOUR_INGEST_SECRET` | The organization's webhook key (header secret) | **Show secret** — owners only, shown once |
| `YOUR_BOARD_ID` | A board (schedule) id, optional | Each board's address in the **Opsgenie** tab |
| `YOUR_URL_TOKEN` | The Webhook URL token, for tools that can't set a header | **Webhook URL** tab — off until an owner turns it on |
| `YOUR_HEARTBEAT_TOKEN` | One heartbeat's token | **Heartbeats → Add a heartbeat** — shown once |

## Examples

| Source | Files | What it does |
| --- | --- | --- |
| **Prometheus Alertmanager** | [`alertmanager/opsgenie-receiver.yml`](alertmanager/opsgenie-receiver.yml) | Keep your `opsgenie_configs` receiver, change `api_url` and `api_key`. Resolved alerts resolve the page. |
| | [`alertmanager/run-both.yml`](alertmanager/run-both.yml) | Send to Opsgenie and TeamPager side by side while you switch. |
| **Grafana Alerting** | [`grafana/README.md`](grafana/README.md) | Step by step in the Grafana UI, for both contact points below. |
| | [`grafana/provisioning/opsgenie-contact-point.yaml`](grafana/provisioning/opsgenie-contact-point.yaml) | Opsgenie contact point pointed at TeamPager (*Alert API URL* + key). |
| | [`grafana/provisioning/webhook-contact-point.yaml`](grafana/provisioning/webhook-contact-point.yaml) | Webhook contact point with a custom payload. |
| **Amazon CloudWatch** | [`cloudwatch/terraform/main.tf`](cloudwatch/terraform/main.tf) | Alarm → SNS topic → TeamPager, in Terraform. |
| | [`cloudwatch/cloudformation/teampager-sns.yaml`](cloudwatch/cloudformation/teampager-sns.yaml) | The same in CloudFormation. |
| | [`cloudwatch/aws-cli.sh`](cloudwatch/aws-cli.sh) | The same with the AWS CLI, plus a test. |
| **Heartbeats** | [`heartbeat/crontab`](heartbeat/crontab) | A cron job that pings when it succeeds. If it goes quiet, someone is paged. |
| | [`heartbeat/systemd/`](heartbeat/systemd/) | A systemd service + timer that pings after a successful run. |
| | [`heartbeat/kubernetes/cronjob.yaml`](heartbeat/kubernetes/cronjob.yaml) | A Kubernetes CronJob that pings after the job. |
| | [`heartbeat/ping.ps1`](heartbeat/ping.ps1) | The PowerShell line, for Windows scheduled tasks. |
| **By hand** | [`curl/send-page.sh`](curl/send-page.sh) · [`curl/send-page.ps1`](curl/send-page.ps1) | Send a test page from a terminal. |
| | [`curl/page-url.sh`](curl/page-url.sh) | Page with everything in the URL (no header). |

## Guides

Each example matches a guide on the site, with the reasoning, what carries over and how to test:

- [Migrate from Opsgenie](https://www.teampager.io/migrate-from-opsgenie?utm_source=github&utm_medium=examples)
- [Alertmanager: replace Opsgenie by changing `api_url`](https://www.teampager.io/alertmanager-opsgenie?utm_source=github&utm_medium=examples)
- [Grafana: point your Opsgenie contact point somewhere else](https://www.teampager.io/grafana-opsgenie?utm_source=github&utm_medium=examples)
- [Opsgenie heartbeats: where to move them](https://www.teampager.io/opsgenie-heartbeats?utm_source=github&utm_medium=examples)
- [Make an Alertmanager alert ring a phone](https://www.teampager.io/alertmanager-phone-call?utm_source=github&utm_medium=examples)
- [Make a Grafana alert ring a phone](https://www.teampager.io/grafana-alert-phone-call?utm_source=github&utm_medium=examples)
- [Make a CloudWatch alarm ring a phone](https://www.teampager.io/cloudwatch-alarm-phone-call?utm_source=github&utm_medium=examples)
- [Help: sending alerts to TeamPager](https://www.teampager.io/help?utm_source=github&utm_medium=examples)

## Good to know

- **Keep secrets out of git.** The webhook key, the URL token and heartbeat URLs can all page your team. Use your secret store (`api_key_file`, Kubernetes Secrets, Terraform variables, environment variables) rather than pasting them into a repository.
- **Rotating** a key or a token in TeamPager stops the old one immediately: anything still using it gets `401`.
- **Board.** Without a board in the address, pages go to your oldest board.
- **Duplicates.** The same alert key while the page is open doesn't page twice. Once the page is resolved, the same key pages again.

## Try it

[**Start free — no card**](https://www.teampager.io/?utm_source=github&utm_medium=examples). Free covers five people on call.

Found a mistake, or want an example for another tool? Open an issue.

## License

[MIT](LICENSE). Copy, change and use these examples however you like.
