# M13 P19 全仓真实逻辑进度基线

- 自研 `.cpp` 总数：1095
- 分类统计：`{'zig_real_logic': 770, 'proxy_or_fallback_only': 288, 'zig_generic_routed_simd_boundary': 6, 'error_stub_boundary': 1, 'thin_orchestration_or_factory': 23, 'posix_or_dpdk_transport_boundary': 7}`
- 说明：OFH 文件分类直接复用 `M12_OFH_CLOSURE.json`；其他模块按直接 Zig 符号调用与 `SRSRAN_USE_ZIG` marker 分类。

## 待深化模块 Top 25（proxy_or_fallback_only）

| 模块 | total | real | proxy |
|---|---:|---:|---:|
| lib/du/du_high | 50 | 5 | 45 |
| lib/e2/e2sm | 16 | 3 | 13 |
| lib/ru/sdr | 12 | 0 | 12 |
| lib/f1ap/du | 19 | 9 | 10 |
| lib/ru/ofh | 11 | 1 | 10 |
| lib/cu_cp/routines | 23 | 14 | 9 |
| lib/e2/common | 9 | 1 | 8 |
| lib/cu_cp | 7 | 0 | 7 |
| lib/du/du_low | 7 | 0 | 7 |
| lib/gateways | 9 | 2 | 7 |
| lib/gtpu | 8 | 1 | 7 |
| lib/security | 10 | 3 | 7 |
| lib/radio/zmq | 7 | 1 | 6 |
| lib/cu_up | 9 | 4 | 5 |
| lib/f1ap/cu_cp | 11 | 6 | 5 |
| lib/instrumentation/traces | 5 | 0 | 5 |
| lib/mac/mac_ctrl | 5 | 0 | 5 |
| lib/ngap | 6 | 1 | 5 |
| lib/ngap/procedures | 11 | 6 | 5 |
| lib/support/executors | 10 | 5 | 5 |
| lib/cu_cp/cu_cp_controller | 4 | 0 | 4 |
| lib/e1ap/cu_cp | 9 | 5 | 4 |
| lib/hal/dpdk | 4 | 0 | 4 |
| lib/pcap | 6 | 2 | 4 |
| lib/rrc/ue | 13 | 9 | 4 |
