# M13 P19 全仓真实逻辑进度基线

- 自研 `.cpp` 总数：1095
- 分类统计：`{'zig_real_logic': 782, 'proxy_or_fallback_only': 276, 'zig_generic_routed_simd_boundary': 6, 'error_stub_boundary': 1, 'thin_orchestration_or_factory': 23, 'posix_or_dpdk_transport_boundary': 7}`
- 说明：OFH 文件分类直接复用 `M12_OFH_CLOSURE.json`；其他模块按直接 Zig 符号调用与 `SRSRAN_USE_ZIG` marker 分类。
- **ASN.1 策略**：ASN.1 编解码库/生成代码（`lib/asn1`、`include/srsran/asn1`）不作为 Zig 手工重写对象；后续直接替换为 Zig 实现的 ASN.1 编解码库。

## 待深化模块 Top 25（proxy_or_fallback_only）

| 模块 | total | real | proxy |
|---|---:|---:|---:|
| lib/du/du_high | 50 | 6 | 44 |
| lib/e2/e2sm | 16 | 4 | 12 |
| lib/ru/sdr | 12 | 0 | 12 |
| lib/cu_cp/routines | 23 | 14 | 9 |
| lib/f1ap/du | 19 | 10 | 9 |
| lib/ru/ofh | 11 | 2 | 9 |
| lib/e2/common | 9 | 1 | 8 |
| lib/cu_cp | 7 | 0 | 7 |
| lib/du/du_low | 7 | 0 | 7 |
| lib/gateways | 9 | 2 | 7 |
| lib/gtpu | 8 | 2 | 6 |
| lib/cu_up | 9 | 4 | 5 |
| lib/f1ap/cu_cp | 11 | 6 | 5 |
| lib/instrumentation/traces | 5 | 0 | 5 |
| lib/ngap | 6 | 1 | 5 |
| lib/ngap/procedures | 11 | 6 | 5 |
| lib/security | 10 | 5 | 5 |
| lib/support/executors | 10 | 5 | 5 |
| lib/cu_cp/cu_cp_controller | 4 | 0 | 4 |
| lib/e1ap/cu_cp | 9 | 5 | 4 |
| lib/hal/dpdk | 4 | 0 | 4 |
| lib/mac/mac_ctrl | 5 | 1 | 4 |
| lib/pcap | 6 | 2 | 4 |
| lib/rrc/ue | 13 | 9 | 4 |
| lib/ru/dummy | 4 | 0 | 4 |
