#!/bin/bash
set -euo pipefail

UDID="${1:?usage: screenshots.sh <udid> <app-path> <out-dir>}"
APP="${2:?missing app path}"
OUT="${3:-screenshots}"

xcrun simctl bootstatus "$UDID" -b >/dev/null 2>&1 || true
xcrun simctl status_bar "$UDID" override \
  --time "9:41" \
  --dataNetwork wifi --wifiMode active --wifiBars 3 \
  --cellularMode active --cellularBars 4 \
  --batteryState charged --batteryLevel 100 || true
xcrun simctl install "$UDID" "$APP"
mkdir -p "$OUT"

for screen in today island islandnight ocean insights review backfill settings recovery onboarding entry breathe sharecard; do
  xcrun simctl terminate "$UDID" com.heartisle.app >/dev/null 2>&1 || true
  sleep 1
  xcrun simctl launch "$UDID" com.heartisle.app -uiDemo 1 -screen "$screen" || true
  sleep 12
  xcrun simctl io "$UDID" screenshot --type=jpeg "$OUT/$screen-early.jpg" >/dev/null 2>&1 || true
  sleep 6
  xcrun simctl io "$UDID" screenshot --type=jpeg "$OUT/$screen.jpg"
  rm -f "$OUT/$screen-early.jpg"
  echo "已截图: $screen"
done

echo "全部截图完成"
