# M17 P87AD Direct C++ Cutover 第三十三批：App Metrics JSON Generators 与 Metrics Consumers 内联化

- **cutover 对象**：O-DU high / resource usage / executors / DU-high MAC JSON generator，以及 app resource usage / CU-CP metrics consumer 共 **6 个 C++ 对象**退役；`srsran_cu_cp_unit_metrics_helpers` 转为 INTERFACE（archives **-1**）。
- **直接构建指标**：direct manifest 由 **917 target-sources / 910 objects / 175 archives** 降至 **911 target-sources / 904 C++ objects / 174 archives**（**-6 objects / -1 archive**；累计自 P87 1068→904 = **-164 objects**），combos **67**。
- **兼容性**：ABI/wrap 不变（1192 exports / 1191 header decls、92 wrap）；P64/P76–P87AC 审计全部重新生成并通过；48 个 `lib/asn1` 白名单不变。
- **P87AD 门禁**：Zig **353/353**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **100% tests passed, 0 tests failed out of 64**、fallback **100% tests passed, 0 tests failed out of 43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ three-way ping 0% loss / TCP **61.3 Mbps** / crc=OK 13409 KO 0、直接 gNB `d4ab71e5569b7bbe39b6c5fec523a14399a19e3930bd12a7bbcd0e6f37bea13c`；证据 `results_zmq/m11_p87ad/`。
- **审计**：`M17_P87AD_DIRECT_CPP_CUTOVER_BATCH33_AUDIT.json` **9/9 checks**；48 个 `lib/asn1` 白名单生成文件保持不变。
