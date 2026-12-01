#!/usr/bin/env bash
# Amazon CloudWatch alarm -> SNS topic -> TeamPager, with the AWS CLI.
#
# Before you run it: in TeamPager, open Organization -> Integrations -> CloudWatch,
# turn on the Webhook URL, show the token and copy the HTTPS endpoint. SNS can't
# send a header, so the token is in the URL (query k= only). Don't use the sample
# page URL from the Webhook URL tab: that one sets a title for every alarm.
#
# Guide: https://www.teampager.io/cloudwatch-alarm-phone-call?utm_source=github&utm_medium=examples
set -euo pipefail

# Keep the endpoint out of your shell history and your repository.
: "${TEAMPAGER_ENDPOINT:?set TEAMPAGER_ENDPOINT to https://hooks.teampager.io/webhooks/YOUR_ORG_ID?k=YOUR_URL_TOKEN}"

# 1. A standard SNS topic, in the alarm's region.
TOPIC_ARN=$(aws sns create-topic --name teampager --query TopicArn --output text)

# 2. Subscribe TeamPager with HTTPS. It confirms by itself: wait until the
#    subscription reads Confirmed. The confirmation is not a page.
aws sns subscribe --topic-arn "$TOPIC_ARN" --protocol https \
  --notification-endpoint "$TEAMPAGER_ENDPOINT"

# 3. Notify the topic in the ALARM state only (--alarm-actions, no --ok-actions).
#    The alarm name is the page title. The same alarm is the same page while it is open.
#    Replace the metric, threshold and period with your own.
aws cloudwatch put-metric-alarm --alarm-name 'Disk full on db-1' \
  --namespace CWAgent --metric-name disk_used_percent \
  --dimensions Name=host,Value=db-1 Name=path,Value=/ \
  --statistic Maximum --period 300 --evaluation-periods 1 \
  --threshold 90 --comparison-operator GreaterThanThreshold \
  --alarm-actions "$TOPIC_ARN"

# 4. Test end to end. This pages whoever is on call; resolve the page in Alerts afterwards.
#    CloudWatch puts the alarm back in its real state at the next evaluation;
#    that doesn't change the page.
# aws cloudwatch set-alarm-state --alarm-name 'Disk full on db-1' \
#   --state-value ALARM --state-reason 'TeamPager test'
