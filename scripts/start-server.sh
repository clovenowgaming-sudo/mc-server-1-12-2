#!/bin/bash
set -e

# Waktu maksimal server jalan sebelum di-stop otomatis (detik).
# 5 jam 45 menit, kasih jeda sebelum runner GitHub Actions dimatikan paksa di 6 jam.
MAX_RUNTIME_SECONDS=$((5*3600 + 45*60))

# Named pipe buat ngirim command "stop" ke server lewat stdin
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
