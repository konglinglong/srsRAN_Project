# M13 阶段收口审计（M14 继续）

- 自研 `.cpp` 总数：1095
- 分类统计：`{'error_stub_boundary': 1, 'posix_or_dpdk_transport_boundary': 7, 'proxy_or_fallback_only': 276, 'thin_orchestration_or_factory': 23, 'zig_generic_routed_simd_boundary': 6, 'zig_real_logic': 782}`
- OFH 收口：{'error_stub_boundary': 1, 'posix_or_dpdk_transport_boundary': 7, 'thin_orchestration_or_factory': 23, 'zig_generic_routed_simd_boundary': 6, 'zig_real_logic': 29}，未迁移真实逻辑 0
- **full_repo_migration_closed: false**
- **remaining_proxy_or_fallback_only: 276**
- P20–P25 已完成迁移批次审计全部 completed；P7/P8A/P8D/P8B 边界与 ABI 约束保持通过。

## 剩余 proxy/fallback-only 模块 Top 30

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
| lib/support/resource_usage | 4 | 0 | 4 |
| lib/cu_cp/cu_up_processor | 3 | 0 | 3 |
| lib/du | 4 | 1 | 3 |
| lib/e1ap/cu_up | 8 | 5 | 3 |
| lib/e1ap/gateways | 3 | 0 | 3 |

## 结论与后续
- M13 P19–P26 阶段任务已完成，但全仓仍有剩余 proxy/fallback-only 文件，不能宣称全仓真实逻辑迁移已完成。
- 按中日韩/既有政策，当前不触发最终双 B210 32 分钟长稳；待 M14 清除剩余真实逻辑 backlog 后再安排最终双 B210 长稳并归档。
- **ASN.1 策略**：`lib/asn1`/`include/srsran/asn1` 的 ASN.1 编解码库与生成代码**不要用 Zig 重写**，不计入 M14 手工迁移 backlog；后续直接替换为 Zig 实现的 ASN.1 编解码库。
- 本轮门禁：Zig 324/324、M11 CTest 307/307、fallback 153/153、ZeroMQ TCP 51.8 Mbps / crc=OK 12123 KO 0、直接 gNB `76fb4e27e17106933ce66e14f6d9e9c5e5924fce6372464eddf7adb79891136f`。
