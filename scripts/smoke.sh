#!/usr/bin/env sh
set -eu
cd "$(dirname "$0")/.."
topic="lab/smoke/$(date +%s)-$$"
payload="mqttlibs-smoke-ok"
tmpdir=$(mktemp -d)
subscriber_pid=""
cleanup() {
  if [ -n "$subscriber_pid" ]; then
    kill "$subscriber_pid" 2>/dev/null || true
    wait "$subscriber_pid" 2>/dev/null || true
  fi
  rm -f "$tmpdir/received" "$tmpdir/error"
  rmdir "$tmpdir"
}
trap cleanup 0
trap 'exit 130' INT
trap 'exit 143' TERM

# Broker readiness is bounded by Compose. Retained data avoids a subscription race.
docker compose up -d --wait --wait-timeout 45
docker compose exec -T broker mosquitto_pub -h localhost -q 1 -r -t "$topic" -m "$payload"
docker compose exec -T broker mosquitto_sub -h localhost -q 1 -t "$topic" -C 1 -W 10 > "$tmpdir/received" 2> "$tmpdir/error" &
subscriber_pid=$!
if wait "$subscriber_pid"; then
  subscriber_pid=""
else
  subscriber_pid=""
  cat "$tmpdir/error" >&2
  exit 1
fi
docker compose exec -T broker mosquitto_pub -h localhost -q 1 -r -n -t "$topic"
received=$(cat "$tmpdir/received")
if [ "$received" != "$payload" ]; then
  echo "Smoke test failed: received unexpected payload" >&2
  exit 1
fi
echo "PASS: QoS 1 retained publish/subscribe round trip"
