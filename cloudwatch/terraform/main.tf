# Amazon CloudWatch alarm -> SNS topic -> TeamPager, in Terraform.
#
# Before you apply: in TeamPager, open Organization -> Integrations -> CloudWatch,
# turn on the Webhook URL, show the token and copy the HTTPS endpoint. SNS can't
# send a header, so the token is in the URL (query k= only).
#
# Pass the endpoint as a variable, never in a committed file:
#   export TF_VAR_teampager_endpoint='https://hooks.teampager.io/webhooks/YOUR_ORG_ID?k=YOUR_URL_TOKEN'
#   terraform apply
#
# Guide: https://www.teampager.io/cloudwatch-alarm-phone-call?utm_source=github&utm_medium=examples

terraform {
  required_providers {
    aws = {
      source = "hashicorp/aws"
    }
  }
}

# Create the topic in the alarm's region. The endpoint is the same everywhere.
provider "aws" {
  region = var.region
}

variable "region" {
  type    = string
  default = "us-east-1"
}

variable "teampager_endpoint" {
  description = "HTTPS endpoint from TeamPager (Organization -> Integrations -> CloudWatch). Anyone with it can page your team."
  type        = string
  sensitive   = true
}

variable "instance_id" {
  description = "The EC2 instance this example alarm watches. Replace the alarm with your own metric."
  type        = string
}

# A standard SNS topic (not FIFO).
resource "aws_sns_topic" "teampager" {
  name = "teampager"
}

# HTTPS subscription. TeamPager confirms it by itself, so Terraform doesn't wait
# for you: in the SNS console it reads Confirmed within seconds.
resource "aws_sns_topic_subscription" "teampager" {
  topic_arn              = aws_sns_topic.teampager.arn
  protocol               = "https"
  endpoint               = var.teampager_endpoint
  endpoint_auto_confirms = true
}

# The alarm name becomes the page title: the words a phone call reads out.
# Name alarms the way you'd want to hear them at 3 a.m.
resource "aws_cloudwatch_metric_alarm" "cpu_high" {
  alarm_name          = "High CPU on web-1"
  namespace           = "AWS/EC2"
  metric_name         = "CPUUtilization"
  dimensions          = { InstanceId = var.instance_id }
  statistic           = "Average"
  period              = 300
  evaluation_periods  = 2
  threshold           = 90
  comparison_operator = "GreaterThanThreshold"

  # Notify in the ALARM state only. OK and insufficient-data notices are ignored
  # by TeamPager: an alarm going back to OK doesn't close the page.
  alarm_actions = [aws_sns_topic.teampager.arn]
}

output "topic_arn" {
  description = "Point your other alarms' alarm_actions at this topic."
  value       = aws_sns_topic.teampager.arn
}

# Test it end to end (pages whoever is on call):
#   aws cloudwatch set-alarm-state --alarm-name 'High CPU on web-1' \
#     --state-value ALARM --state-reason 'TeamPager test'
# Then resolve the page in TeamPager's Alerts.
