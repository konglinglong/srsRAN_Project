#!/usr/bin/env bash
set -euo pipefail
ROOT="${SRS_WORKSPACE_ROOT:-/data/workspace/srs}"
PROJECT="$ROOT/srsRAN_Project"
SRS4G="$ROOT/srsRAN_4G"
CFG_GNB="$ROOT/configs/gnb_b210_n3.yaml"
CFG_UE="$ROOT/configs/ue_b210.conf"
RES="${B210_RESULTS_DIR:-$ROOT/results_b210_stability}"
STABILITY_MINUTES="${STABILITY_MINUTES:-3}"
GNB_DIR="$PROJECT/build/apps/gnb"
UE_DIR="$SRS4G/build/srsue/src"

mkdir -p "$RES"
exec > >(tee "$RES/run_stdout.log") 2>&1

cleanup() {
  pkill -9 -x ping 2>/dev/null || true
  pkill -9 -x srsue 2>/dev/null || true
  pkill -9 -x gnb 2>/dev/null || true
  sleep 1
  ip netns del ue1 2>/dev/null || true
}
trap cleanup EXIT

cleanup
ip route del 10.45.0.0/16 via 10.53.1.2 2>/dev/null || true
ip route add 10.45.0.0/16 via 10.53.1.2
ip netns add ue1

cp -f "$CFG_GNB" "$RES/gnb_b210_n3.yaml"
cp -f "$CFG_UE" "$RES/ue_b210.conf"
cp -f "$0" "$RES/run_b210_stability.sh"
"$PROJECT/scripts/b210_preflight.sh" --max-load "${B210_MAX_LOAD:-2.0}" | tee "$RES/preflight.log"
sha256sum "$GNB_DIR/gnb" > "$RES/gnb_sha256.txt"
strings "$GNB_DIR/gnb" | grep -c srsran_ofh_zig > "$RES/gnb_ofh_zig_symbols.txt" || true
strings "$GNB_DIR/gnb" | grep -c srsran_radio_zig > "$RES/gnb_radio_zig_symbols.txt" || true

echo "[b210-stability] starting gNB: $(date -Is)"
rm -f /tmp/gnb_b210.log
cd "$GNB_DIR"
nice -n -20 taskset -c 0-7 ./gnb -c "$CFG_GNB" > "$RES/gnb_stdout.log" 2>&1 &
GNB_PID=$!
echo "$GNB_PID" > "$RES/gnb.pid"
sleep 20
if ! kill -0 "$GNB_PID" 2>/dev/null; then
  echo "gNB exited early"; tail -120 "$RES/gnb_stdout.log"; exit 1
fi

echo "[b210-stability] starting srsUE: $(date -Is)"
rm -f /tmp/ue_b210.log
cd "$UE_DIR"
nice -n -20 taskset -c 8-15 ./srsue "$CFG_UE" > "$RES/ue_stdout.log" 2>&1 &
UE_PID=$!
echo "$UE_PID" > "$RES/ue.pid"
attached=0
for _ in $(seq 1 180); do
  if grep -qa "PDU Session Establishment successful" "$RES/ue_stdout.log" && \
     grep -qa "RRC NR reconfiguration successful" "$RES/ue_stdout.log"; then
    attached=1
    break
  fi
  if ! kill -0 "$UE_PID" 2>/dev/null; then
    echo "srsUE exited early"; tail -120 "$RES/ue_stdout.log"; exit 1
  fi
  sleep 1
done
if [[ "$attached" != "1" ]]; then
  echo "UE did not attach / establish PDU session"; tail -160 "$RES/ue_stdout.log"; exit 1
fi
UE_IP=$(grep -aoP 'PDU Session Establishment successful\. IP: \K[0-9.]+' "$RES/ue_stdout.log" | tail -n1)
echo "UE_IP=$UE_IP"
for _ in $(seq 1 30); do
  ip netns exec ue1 ip link show tun_srsue >/dev/null 2>&1 && break
  sleep 1
done
ip netns exec ue1 ip link show tun_srsue > "$RES/ue_netdev.txt"
ip netns exec ue1 ip link set tun_srsue up
ip netns exec ue1 ip route replace default via 10.45.1.1 dev tun_srsue
ip netns exec ue1 ip route show > "$RES/ue_routes.txt"
sleep 2

echo "[b210-stability] initial bidirectional ping: $(date -Is)"
ip netns exec ue1 ping -c 5 -W 2 10.45.1.1 | tee "$RES/ping_ue_to_gw.log"
ip netns exec ue1 ping -c 10 -W 2 10.45.1.1 | tee "$RES/ping_ue_to_gw_extended.log"
ping -c 5 -W 2 "$UE_IP" | tee "$RES/ping_host_to_ue.log"
ping -c 10 -W 2 "$UE_IP" | tee "$RES/ping_host_to_ue_extended.log"

START_TS=$(date +%s)
echo "[b210-stability] stability start $(date -Is) epoch=$START_TS duration=${STABILITY_MINUTES}min"
: > "$RES/stability_status.log"
DURATION_SECS=$((STABILITY_MINUTES * 60))
ip netns exec ue1 ping -i 1 -W 2 -w "$DURATION_SECS" 10.45.1.1 > "$RES/ping_ue_to_gw_stability.log" 2>&1 &
PING_UE_PID=$!
ping -i 1 -W 2 -w "$DURATION_SECS" "$UE_IP" > "$RES/ping_host_to_ue_stability.log" 2>&1 &
PING_HOST_PID=$!

while true; do
  NOW=$(date +%s)
  ELAPSED=$((NOW - START_TS))
  GNB_ALIVE=0; UE_ALIVE=0
  kill -0 "$GNB_PID" 2>/dev/null && GNB_ALIVE=1
  kill -0 "$UE_PID" 2>/dev/null && UE_ALIVE=1
  RF_FAIL=$(grep -ac 'Real-time failure' /tmp/gnb_b210.log 2>/dev/null || true)
  echo "$(date -Is) elapsed=${ELAPSED}s gnb_alive=$GNB_ALIVE ue_alive=$UE_ALIVE rf_failures=$RF_FAIL" >> "$RES/stability_status.log"
  if [[ "$GNB_ALIVE" != "1" || "$UE_ALIVE" != "1" ]]; then
    echo "[b210-stability] process died at elapsed=${ELAPSED}s"
    break
  fi
  if [[ "$ELAPSED" -ge "$DURATION_SECS" ]]; then
    break
  fi
  sleep 30
done

wait "$PING_UE_PID" 2>/dev/null || true
wait "$PING_HOST_PID" 2>/dev/null || true
END_TS=$(date +%s)
echo "[b210-stability] stability end $(date -Is) epoch=$END_TS elapsed=$((END_TS - START_TS))s"

echo "[b210-stability] final bidirectional ping: $(date -Is)"
ip netns exec ue1 ping -c 5 -W 2 10.45.1.1 | tee "$RES/ping_ue_to_gw_final.log"
ping -c 5 -W 2 "$UE_IP" | tee "$RES/ping_host_to_ue_final.log"

cp -f /tmp/gnb_b210.log "$RES/gnb_b210.log" 2>/dev/null || true
cp -f /tmp/ue_b210.log "$RES/ue_b210.log" 2>/dev/null || true
gzip -c "$RES/gnb_b210.log" > "$RES/gnb_b210.log.gz" 2>/dev/null || true
gzip -c "$RES/ue_b210.log" > "$RES/ue_b210.log.gz" 2>/dev/null || true
RF_FAIL=$(grep -ac 'Real-time failure' "$RES/gnb_b210.log" 2>/dev/null || true)
echo "[b210-stability] Real-time failure count: $RF_FAIL"
grep -aE "Random Access|RRC Connected|PDU Session|RRC NR reconfiguration" "$RES/ue_stdout.log" > "$RES/ue_summary.log" || true
{
  echo "stability_seconds=$((END_TS - START_TS))"
  echo "rf_failures=$RF_FAIL"
  echo "ue_to_gw_initial: $(grep -a 'packet loss' "$RES/ping_ue_to_gw.log" | tail -1)"
  echo "host_to_ue_initial: $(grep -a 'packet loss' "$RES/ping_host_to_ue.log" | tail -1)"
  echo "ue_to_gw_extended: $(grep -a 'packet loss' "$RES/ping_ue_to_gw_extended.log" | tail -1)"
  echo "host_to_ue_extended: $(grep -a 'packet loss' "$RES/ping_host_to_ue_extended.log" | tail -1)"
  echo "ue_to_gw_stability: $(grep -a 'packet loss' "$RES/ping_ue_to_gw_stability.log" | tail -1)"
  echo "host_to_ue_stability: $(grep -a 'packet loss' "$RES/ping_host_to_ue_stability.log" | tail -1)"
  echo "ue_to_gw_final: $(grep -a 'packet loss' "$RES/ping_ue_to_gw_final.log" | tail -1)"
  echo "host_to_ue_final: $(grep -a 'packet loss' "$RES/ping_host_to_ue_final.log" | tail -1)"
} | tee "$RES/stability_summary.txt"

STATUS=0
grep -q "0% packet loss" "$RES/ping_ue_to_gw_stability.log" || STATUS=1
grep -q "0% packet loss" "$RES/ping_host_to_ue_stability.log" || STATUS=1
grep -q "0% packet loss" "$RES/ping_ue_to_gw_final.log" || STATUS=1
grep -q "0% packet loss" "$RES/ping_host_to_ue_final.log" || STATUS=1
[[ "$RF_FAIL" == "0" ]] || STATUS=1
[[ $((END_TS - START_TS)) -ge $((STABILITY_MINUTES * 60)) ]] || STATUS=1
echo "[b210-stability] finished: $(date -Is) status=$STATUS"
exit "$STATUS"
