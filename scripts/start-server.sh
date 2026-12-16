#!/bin/bash
set -e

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

# Username yang otomatis di-OP begitu server selesai start.
# Tambah nama lain di sini kalau perlu, pisah spasi.
AUTO_OP_USERS="Zwixxon"

mkfifo server_input
exec 3<>server_input

java -Xmx4G -Xms2G -jar server.jar nogui <&3 &
SERVER_PID=$!

# Tunggu server selesai start, baru kirim command /op otomatis
(
  for i in $(seq 1 150); do
    if [ -f logs/latest.log ] && grep -q "Done (" logs/latest.log; then
      for user in $AUTO_OP_USERS; do
        echo "op $user" >&3
        echo "Auto-OP dikirim untuk: $user"
      done
      break
    fi
    sleep 2
  done
) &

(
  sleep "$MAX_RUNTIME_SECONDS"
  echo "stop" >&3
) &
TIMER_PID=$!

wait $SERVER_PID
kill $TIMER_PID 2>/dev/null || true
