#!/bin/bash
set -e

# Ambil durasi dari input workflow (menit), default 350 kalau kosong,
# dan di-clamp maksimal 350 menit karena batas keras GitHub Actions 6 jam.
REQUESTED_MINUTES="${RUNTIME_MINUTES:-350}"
if ! [[ "$REQUESTED_MINUTES" =~ ^[0-9]+$ ]]; then
  REQUESTED_MINUTES=350
fi
if [ "$REQUESTED_MINUTES" -gt 350 ]; then
  echo "Durasi diminta ${REQUESTED_MINUTES} menit, tapi di-clamp ke 350 menit (batas aman GitHub Actions)."
  REQUESTED_MINUTES=350
fi

MAX_RUNTIME_SECONDS=$((REQUESTED_MINUTES * 60))
echo "Server akan jalan maksimal ${REQUESTED_MINUTES} menit, lalu auto-stop & save."

mkfifo server_input
exec 3<>server_input

java -Xmx4G -Xms2G -jar server.jar nogui <&3 &
SERVER_PID=$!

(
  sleep "$MAX_RUNTIME_SECONDS"
  echo "stop" >&3
) &
TIMER_PID=$!

wait $SERVER_PID
kill $TIMER_PID 2>/dev/null || true
