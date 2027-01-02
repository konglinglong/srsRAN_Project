#!/usr/bin/env bash
set -euo pipefail
TAG="${1:?usage: m13_batch_gate.sh <tag> [--targets \"t1 t2\"] [--ctest-regex \"regex\"]}"
shift || true
ORACLE_TARGETS=""
ORACLE_REGEX=""
while [[ $# -gt 0 ]]; do
  case "$1" in
    --targets) ORACLE_TARGETS="$2"; shift 2 ;;
    --ctest-regex) ORACLE_REGEX="$2"; shift 2 ;;
    *) echo "unknown argument: $1" >&2; exit 2 ;;
  esac
done
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
OUT="/tmp/opencode/${TAG}"
mkdir -p "$OUT"

zig fmt --check build.zig zig > "$OUT/zig_fmt_check.log" 2>&1
./scripts/zig-fast.sh build test-fast --summary all > "$OUT/m11_fast_debug.log" 2>&1
./scripts/zig-fast.sh build test-fast -Dtest-optimize=ReleaseSafe --summary all > "$OUT/m11_fast_releasesafe.log" 2>&1
python3 scripts/gen_cpp_build_manifest.py --check --output zig/apps/cpp_build_manifest.txt > "$OUT/manifest_check.log" 2>&1
./scripts/zig-fast.sh build -Dcmake=false > "$OUT/direct_gnb.log" 2>&1
./scripts/zig-fast.sh build test > "$OUT/zig_build_test.log" 2>&1

cmake -S . -B build-zig/cmake-test \
  -DSRSRAN_ZIG_SRSVEC_LIB="$PWD/zig-out/lib/libsrsvec_zig.a" \
  -DSRSRAN_ZIG_SUPPORT_LIB="$PWD/zig-out/lib/libsrsran_support_zig.a" \
  -DSRSRAN_ZIG_SRSLOG_LIB="$PWD/zig-out/lib/libsrslog_zig.a" \
  -DSRSRAN_ZIG_PCAP_LIB="$PWD/zig-out/lib/libsrsran_pcap_zig.a" \
  -DSRSRAN_ZIG_CONFIG_LIB="$PWD/zig-out/lib/libsrsran_config_zig.a" \
  -DSRSRAN_ZIG_RAN_LIB="$PWD/zig-out/lib/libsrsran_ran_zig.a" \
  -DSRSRAN_ZIG_FAPI_LIB="$PWD/zig-out/lib/libsrsran_fapi_zig.a" \
  -DSRSRAN_ZIG_PROTO_LIB="$PWD/zig-out/lib/libsrsran_proto_zig.a" \
  -DSRSRAN_ZIG_UP_LIB="$PWD/zig-out/lib/libsrsran_up_zig.a" \
  -DSRSRAN_ZIG_MAC_LIB="$PWD/zig-out/lib/libsrsran_mac_zig.a" \
  -DSRSRAN_ZIG_PHY_LIB="$PWD/zig-out/lib/libsrsran_phy_zig.a" \
  -DSRSRAN_ZIG_OFH_LIB="$PWD/zig-out/lib/libsrsran_ofh_zig.a" \
  -DSRSRAN_ZIG_RADIO_LIB="$PWD/zig-out/lib/libsrsran_radio_zig.a" \
  -DSRSRAN_ZIG_APPS_LIB="$PWD/zig-out/lib/libsrsran_apps_zig.a" > "$OUT/cmake_reconfigure.log" 2>&1

if [[ -n "$ORACLE_TARGETS" ]]; then
  # shellcheck disable=SC2086
  cmake --build build-zig/cmake-test --target $ORACLE_TARGETS --parallel 8 > "$OUT/oracle_build.log" 2>&1
  # shellcheck disable=SC2086
  cmake --build build-zig/cmake-fallback --target $ORACLE_TARGETS --parallel 8 > "$OUT/oracle_fallback_build.log" 2>&1
fi
if [[ -n "$ORACLE_REGEX" ]]; then
  ctest --test-dir build-zig/cmake-test -R "$ORACLE_REGEX" --output-on-failure -j 4 > "$OUT/oracle_ctest.log" 2>&1
  ctest --test-dir build-zig/cmake-fallback -R "$ORACLE_REGEX" --output-on-failure -j 4 > "$OUT/oracle_fallback_ctest.log" 2>&1
fi

M11_REGEX='^(ecpri_|vlan_ethernet|ethernet_frame_pool|slot_symbol_point|ofh_|ru_ofh_config_validator|sequence_identifier_generator|radio_zmq_validator|radio_uhd_validator|RadioZmqValidatorTest|radio_zmq_loopback|worker_manager_cpu_affinity_test|ru_ofh_config_validator_app_test|du_high_scheduler_cell_metrics_consumer_stdout_test|ru_sdr_config_validator_app_test|du_low_config_validator_app_test|du_low_config_translator_app_test|cu_up_config_validator_app_test|split6_o_du_low_config_validator_app_test|cu_cp_config_validator_app_test|du_high_config_(validator|translator)_app_test|ConfigTranslatorsAppTest\..*|tdd_ul_dl_config_test|cce_to_prb_mapping_test|gtpu_test|gtpu_ie_test|sch_segmentation_test|srs_bandwidth_configuration_test|srs_information_test|vrb_to_prb_test|ptrs_pattern_test|pdcch_type0_css_occasions_test|pdcch_type0_css_coreset_config_test|search_space_test|csi_report_config_helpers_test|pusch_antenna_port_mapping_test|prach_preamble_information_test|pdsch_antenna_port_mapping_test|uci_part2_size_calculator.*|drx_config_test.*|e1ap_cause_converters_test.*|f1ap_cause_converters_test.*|ngap_cause_converters_test.*|precoding_codebooks_test.*|prach_configuration_lookup_test.*|prach_helper_test.*|pusch_tpmi_select_test.*|(pusch|pdsch)_dmrs_symbol_mask_test|prbs_calculator_test|pucch_default_resource_test|csi_helpers_test|pdcch_aggregation_level_calculator_test|(pdsch|pusch)_default_time_allocation_test|pucch_guardbands_test|vrb_alloc_test|mac_pbr_lc_helpers_test|mac_rar_encoder_helpers_test|mac_ul_subpdu_parse_helpers_test|mac_dl_sch_pdu_helpers_test|csi_report_on_puxch_helpers_zig_test.*|csi_report_on_pucch_helpers_zig_test.*|csi_report_on_pusch_helpers_zig_test.*|csi_report_on_puxch_unpack_zig_test.*)'
ctest --test-dir build-zig/cmake-test -R "$M11_REGEX" --output-on-failure -j 4 > "$OUT/m11_ctest.log" 2>&1
FALLBACK_REGEX='^(worker_manager_cpu_affinity_test|ru_ofh_config_validator_app_test|ru_sdr_config_validator_app_test|du_low_config_validator_app_test|du_low_config_translator_app_test|cu_up_config_validator_app_test|split6_o_du_low_config_validator_app_test|cu_cp_config_validator_app_test|du_high_config_(validator|translator)_app_test|ConfigTranslatorsAppTest\..*|psup_packing_test|tdd_ul_dl_config_test|cce_to_prb_mapping_test|gtpu_test|gtpu_ie_test|sch_segmentation_test|srs_bandwidth_configuration_test|srs_information_test|vrb_to_prb_test|ptrs_pattern_test|pdcch_type0_css_occasions_test|pdcch_type0_css_coreset_config_test|search_space_test|csi_report_config_helpers_test|pusch_antenna_port_mapping_test|prach_preamble_information_test|pdsch_antenna_port_mapping_test|uci_part2_size_calculator.*|drx_config_test.*|e1ap_cause_converters_test.*|f1ap_cause_converters_test.*|ngap_cause_converters_test.*|precoding_codebooks_test.*|prach_configuration_lookup_test.*|prach_helper_test.*|pusch_tpmi_select_test.*|(pusch|pdsch)_dmrs_symbol_mask_test|prbs_calculator_test|pucch_default_resource_test|csi_helpers_test|pdcch_aggregation_level_calculator_test|(pdsch|pusch)_default_time_allocation_test|pucch_guardbands_test|vrb_alloc_test|mac_pbr_lc_helpers_test|mac_rar_encoder_helpers_test|mac_ul_subpdu_parse_helpers_test|mac_dl_sch_pdu_helpers_test|csi_report_on_puxch_helpers_zig_test.*|csi_report_on_pucch_helpers_zig_test.*|csi_report_on_pusch_helpers_zig_test.*|csi_report_on_puxch_unpack_zig_test.*)'
ctest --test-dir build-zig/cmake-fallback -R "$FALLBACK_REGEX" --output-on-failure -j 4 > "$OUT/fallback_ctest.log" 2>&1

python3 - <<'PY' "$OUT/config_matrix.txt"
import subprocess, pathlib, sys
out=pathlib.Path(sys.argv[1]); root=pathlib.Path('.')
old=str(root/'build-zig/cmake-fallback/apps/gnb/gnb'); new=str(root/'zig-out/bin/gnb')
configs=sorted(list((root/'configs').glob('*.yml'))+list((root/'configs').glob('*.yaml')))+[root/'../configs/gnb_zmq_info.yaml',root/'../configs/gnb_b210_n3.yaml']
lines=[]; match=0; sameout=0
for cfg in configs:
    if not cfg.exists(): continue
    res=[]; outs=[]
    for exe in (old,new):
        p=subprocess.run([exe,'-c',str(cfg),'--dryrun'],capture_output=True,timeout=15)
        res.append(p.returncode); outs.append((p.stdout,p.stderr))
    def norm(o):
        return '\n'.join(l for l in (o[0]+o[1]).decode().splitlines() if not l.startswith('--== srsRAN gNB')).strip()
    same=norm(outs[0])==norm(outs[1])
    if res[0]==res[1]: match+=1
    if same: sameout+=1
    lines.append(f"{cfg.name:45s} old={res[0]:3d} new={res[1]:3d} same_rc={res[0]==res[1]} same_out_norm={same}")
lines.append(f"PARSE_EXIT_MATCH {match}/{len(lines)} SAME_OUT_NORM {sameout}/{len(lines)}")
out.write_text('\n'.join(lines)+'\n')
PY

./scripts/zig-fast.sh build -Dcmake=false -Dtarget=aarch64-linux-gnu > "$OUT/aarch64_cross.log" 2>&1
./scripts/zig-fast.sh build -Dcmake=false > "$OUT/native_restore.log" 2>&1

cd /data/workspace/srs
rm -rf results
GNB_CONFIG_NAME=gnb_zmq_info.yaml UE_CONFIG_NAME=ue_zmq.conf SKIP_CORE=1 bash /data/workspace/srs/run_zero_zmq_e2e.sh > "$OUT/zmq_stdout.log" 2>&1
pkill -9 -x srsue 2>/dev/null || true
pkill -9 -x gnb 2>/dev/null || true
sleep 1
ip netns del ue1 2>/dev/null || true
mkdir -p "$OUT/zmq"
cp -a /data/workspace/srs/results/. "$OUT/zmq/"
cp -f "$OUT/zmq_stdout.log" "$OUT/zmq/run_stdout.log"
cp -f /tmp/gnb.log "$OUT/zmq/gnb_info.log"
gzip -c "$OUT/zmq/gnb_info.log" > "$OUT/zmq/gnb_info.log.gz"
OK_CRC=$(grep -ac "crc=OK" /tmp/gnb.log 2>/dev/null || true)
KO_CRC=$(grep -ac "crc=KO" /tmp/gnb.log 2>/dev/null || true)
echo "crc=OK $OK_CRC crc=KO $KO_CRC" > "$OUT/zmq/gnb_pusch_crc_summary.txt"
echo "source=gnb_info.log" >> "$OUT/zmq/gnb_pusch_crc_summary.txt"
echo "gnb sha256: $(sha256sum "$ROOT/zig-out/bin/gnb")" > "$OUT/zmq/gnb_sha256.txt"
TCP=$(grep -a "receiver" /data/workspace/srs/results/iperf3_tcp_server.log 2>/dev/null | tail -1 | awk '{print $(NF-2)}' || true)
PING=$(grep -ah "packet loss" /data/workspace/srs/results/ping_*.txt 2>/dev/null | tr '\n' ';' || true)

cd "$ROOT"
python3 - <<'PY' "$TAG" "$OUT" "$TCP" "$PING" "$OK_CRC" "$KO_CRC"
import json, pathlib, re, sys, subprocess
tag, out, tcp, ping, okcrc, kocrc = sys.argv[1], pathlib.Path(sys.argv[2]), sys.argv[3], sys.argv[4], sys.argv[5], sys.argv[6]
def read(p):
    try: return (out/p).read_text(errors='ignore')
    except Exception: return ''
def passed_count(text):
    m=re.search(r'(\d+)% tests passed, (\d+) tests failed out of (\d+)', text)
    if m: return int(m.group(3)), int(m.group(2))
    return 0, 0
zig_test_count = len(re.findall(r'^test "', '\n'.join(p.read_text(errors='ignore') for p in pathlib.Path('zig/tests').glob('*.zig')), re.M))
bt_total,bt_fail=passed_count(read('zig_build_test.log'))
m11_total,m11_fail=passed_count(read('m11_ctest.log'))
fb_total,fb_fail=passed_count(read('fallback_ctest.log'))
oracle_line=''
for line in read('oracle_ctest.log').splitlines():
    if 'tests passed' in line: oracle_line=line.strip()
matrix=''
for line in read('config_matrix.txt').splitlines():
    if line.startswith('PARSE_EXIT_MATCH'): matrix=line.strip()
direct_sha=subprocess.check_output(['sha256sum','zig-out/bin/gnb'],text=True).split()[0]
summary={
    'tag':tag,
    'zig_tests':zig_test_count,
    'zig_build_test_total':bt_total,'zig_build_test_fail':bt_fail,
    'm11_ctest_total':m11_total,'m11_ctest_fail':m11_fail,
    'fallback_ctest_total':fb_total,'fallback_ctest_fail':fb_fail,
    'oracle_ctest_line':oracle_line,
    'direct_gnb_sha256':direct_sha,
    'config_matrix':matrix,
    'aarch64_cross_rc':0 if (out/'aarch64_cross.log').exists() else -1,
    'native_restore_rc':0 if (out/'native_restore.log').exists() else -1,
    'zmq_tcp_mbps':tcp,'zmq_ping':ping,'zmq_crc_ok':int(okcrc),'zmq_crc_ko':int(kocrc),
}
(out/'gate_summary.json').write_text(json.dumps(summary,indent=2,sort_keys=True)+'\n')
print(json.dumps(summary,indent=2,sort_keys=True))
PY
