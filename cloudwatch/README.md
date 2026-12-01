# Amazon CloudWatch

A CloudWatch alarm notifies an SNS topic; SNS delivers it to TeamPager, which pages whoever is on call.

| File | Tool |
| --- | --- |
| [`terraform/main.tf`](terraform/main.tf) | Terraform (AWS provider) |
| [`cloudformation/teampager-sns.yaml`](cloudformation/teampager-sns.yaml) | CloudFormation |
| [`aws-cli.sh`](aws-cli.sh) | AWS CLI, with a test |

**The endpoint.** In TeamPager, open **Organization → Integrations → CloudWatch**, turn on the **Webhook URL**, show the token and copy the **HTTPS endpoint**:

```text
https://hooks.teampager.io/webhooks/YOUR_ORG_ID?k=YOUR_URL_TOKEN
```

SNS can't send a header, so the token is in the URL. Treat it like a password: anyone with it can page your team. **Rotate URL token** in TeamPager kills it.

**How it behaves**

- Use a **standard** topic and an **HTTPS** subscription. TeamPager confirms the subscription by itself.
- Notify in the **ALARM** state only. OK and insufficient-data notices are ignored: an alarm going back to OK doesn't close the page. Acknowledge or resolve it in TeamPager.
- The **alarm name** is the page title. The same alarm is the same page while it is open; once resolved, the next ALARM is a new page.
- Works with alarms in any region: create the topic in the alarm's region, the endpoint is the same.

Guide: [Make a CloudWatch alarm ring a phone](https://www.teampager.io/cloudwatch-alarm-phone-call?utm_source=github&utm_medium=examples)
