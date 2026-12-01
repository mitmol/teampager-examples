# Heartbeat from PowerShell (Windows Task Scheduler, or any script).
#
# Create the heartbeat in TeamPager first: Organization -> Integrations ->
# Heartbeats -> Add a heartbeat. Copy the URL: it's shown once.
#
# Guide: https://www.teampager.io/opsgenie-heartbeats?utm_source=github&utm_medium=examples

# Read the URL from the environment rather than pasting it into the script:
#   https://hooks.teampager.io/heartbeat?k=YOUR_HEARTBEAT_TOKEN
$heartbeat = $env:TEAMPAGER_HEARTBEAT

# Your job.
& C:\jobs\backup.ps1

# $? is true only if the job succeeded: no ping on failure, so TeamPager pages
# once Every + Grace have passed.
if ($?) { Invoke-RestMethod -TimeoutSec 10 $heartbeat | Out-Null }
