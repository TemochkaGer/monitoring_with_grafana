#!/bin/bash
echo "=== COMPLETE ALERTING CHAIN CHECK ==="

echo "1. Prometheus rules loaded:"
curl -s "http://localhost:9091/api/v1/rules" | jq -r '.data.groups[].name' 2>/dev/null || echo "No rules found"

echo -e "\n2. Active alerts in Prometheus:"
curl -s "http://localhost:9091/api/v1/alerts" | jq -r '.data.alerts[] | "\(.labels.alertname) - \(.state)"' 2>/dev/null || echo "No active alerts"

echo -e "\n3. Alertmanager status:"
curl -s "http://localhost:9093/api/v2/status" | jq -r '.config.original' 2>/dev/null | head -5 || echo "Cannot connect to Alertmanager"

echo -e "\n4. Alertmanager receivers:"
curl -s "http://localhost:9093/api/v2/receivers" | jq -r '.[].name' 2>/dev/null || echo "No receivers configured"

echo -e "\n5. Manual test alert trigger:"
# Отправляем тестовый алерт в Alertmanager
TEST_ALERT='[
  {
    "labels": {
      "alertname": "ManualTestAlert",
      "severity": "warning",
      "instance": "test-server"
    },
    "annotations": {
      "summary": "Manual test alert",
      "description": "This is a manual test of the alerting system"
    },
    "startsAt": "'$(date -u +"%Y-%m-%dT%H:%M:%SZ")'"
  }
]'

echo "$TEST_ALERT" | curl -X POST "http://localhost:9093/api/v2/alerts" \
  -H "Content-Type: application/json" \
  --data-binary @- && \
  echo "✅ Test alert sent to Alertmanager" || \
  echo "❌ Failed to send test alert"

sleep 2
echo -e "\n6. Checking if test alert appears:"
curl -s "http://localhost:9093/api/v2/alerts" | jq -r '.[] | select(.labels.alertname=="ManualTestAlert") | .labels.alertname' 2>/dev/null && \
  echo "✅ Test alert received by Alertmanager" || \
  echo "❌ Test alert not found"

echo -e "\n7. Summary:"
echo "   - Prometheus: $(curl -s "http://localhost:9091/-/healthy" 2>/dev/null || echo "Not reachable")"
echo "   - Alertmanager: $(curl -s "http://localhost:9093/-/healthy" 2>/dev/null || echo "Not reachable")"
echo "   - Next: Configure notification channels (Telegram/Email/Slack)"
